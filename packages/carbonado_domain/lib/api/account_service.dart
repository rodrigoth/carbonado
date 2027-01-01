import 'package:carbonado_domain/api/asset_split_parser.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/account_performance.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/asset_allocation.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment_gains.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Account service
// ---------------------------------------------------------------------------

class AccountService {
  static const int closingDayMin = 1;
  static const int closingDayMax = 31;

  final LocalStore _store;
  final LogService _log;

  AccountService(this._store, this._log);

  List<Account> list() => _store.accounts.getAll();

  List<Account> listUnarchived() => list().where((account) => !account.archived).toList();

  int balanceCents(Account account) => account.initialBalanceCents + _store.transactions.sumByAccount(account.id);

  List<AccountStats> stats() {
    final usage = {for (final row in _store.transactions.usageByAccount()) row.accountId: row};
    return [
      for (final account in list())
        switch (usage[account.id]) {
          null => AccountStats(accountId: account.id, balanceCents: account.initialBalanceCents),
          final row => AccountStats(
            accountId: account.id,
            balanceCents: account.initialBalanceCents + row.totalCents,
            transactionCount: row.transactionCount,
            lastUsedMs: row.lastUsedMs,
            lastImportedMs: row.lastImportedMs,
            unreconciledCount: row.unreconciledCount,
          ),
        },
    ];
  }

  NetWorth netWorth() => _netWorthOf(list(), balanceCents);

  OpResult<List<MonthNetWorth>> monthEndNetWorth(String year) {
    final budgetYear = BudgetMonth.tryParseYear(year);
    if (budgetYear == null) {
      return _invalid(DateStrings.invalidYear(year), 'Net worth rejected: bad year "$year"');
    }

    final accounts = list();
    final before = {
      for (final total in _store.transactions.sumByAccountBefore(_monthStartMs(budgetYear, 1)))
        total.accountId: total.amountCents,
    };
    final byMonth = <String, Map<int, int>>{};
    for (final total in _store.transactions.sumByAccountAndMonth(budgetYear)) {
      (byMonth[total.accountId] ??= {})[total.month] = total.amountCents;
    }

    int balanceAt(Account account, int month) {
      var cents = before[account.id] ?? 0;
      for (var past = 1; past <= month; past++) {
        cents += byMonth[account.id]?[past] ?? 0;
      }
      final started = account.startDate < _monthStartMs(budgetYear, month + 1);
      return started ? cents + account.initialBalanceCents : cents;
    }

    return OpResult.okData([
      for (var month = 1; month <= BudgetMonth.monthsInYear; month++)
        MonthNetWorth(
          month: BudgetMonth(year: budgetYear, month: month),
          netWorth: _netWorthOf(accounts, (account) => balanceAt(account, month)),
        ),
    ]);
  }

  OpResult<AccountPerformance> performance(String id) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    if (account.onBudget) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AccountStrings.performanceInvestmentsOnly,
        detail: 'Performance rejected: account $id is on budget',
      );
    }
    return OpResult.okData(_performanceOf(account));
  }

  OpResult<InvestmentGains> investmentGains(String year) {
    final gainsYear = BudgetMonth.tryParseYear(year);
    if (gainsYear == null) {
      return _invalid(DateStrings.invalidYear(year), 'Investment gains rejected: bad year "$year"');
    }
    return OpResult.okData(
      InvestmentGains(
        accounts: [
          for (final account in list())
            if (!account.onBudget)
              if (_gainsOf(account, gainsYear) case final gains when !account.archived || gains.hasGains) gains,
        ],
      ),
    );
  }

  AssetAllocation assetAllocation() {
    final totals = <AssetClass?, int>{};
    void add(AssetClass? assetClass, int cents) => totals[assetClass] = (totals[assetClass] ?? 0) + cents;

    for (final account in list()) {
      final cents = account.onBudget ? 0 : balanceCents(account);
      if (cents <= 0) continue;
      if (account.assetSplit.isUnclassified) add(null, cents);
      for (final share in account.assetSplit.allocate(cents)) {
        add(share.assetClass, share.cents);
      }
    }
    final classified = [
      for (final assetClass in AssetClass.values)
        if (totals[assetClass] case final cents? when cents > 0)
          AssetAllocationLine(assetClass: assetClass, cents: cents),
    ]..sort((a, b) => b.cents.compareTo(a.cents));

    return AssetAllocation(
      lines: [
        ...classified,
        if (totals[null] case final cents?) AssetAllocationLine(assetClass: null, cents: cents),
      ],
    );
  }

  OpResult<Account> create({
    required String name,
    required String startDate,
    bool onBudget = true,
    bool showInBudget = true,
    int initialBalanceCents = 0,
    int? closingDay,
    int iconCode = Account.defaultIconCode,
    int colorValue = Account.defaultColorValue,
    String note = '',
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return _invalid(AccountStrings.nameEmpty, 'Account create rejected: empty name');
    }
    if (trimmed.length > Account.nameMaxLength) {
      return _nameTooLong('Account create rejected: name has ${trimmed.length} chars');
    }
    if (_isNameTaken(trimmed, onBudget)) {
      return _invalid(AccountStrings.nameDuplicate, 'Account create rejected: duplicate name "$trimmed"');
    }
    final trimmedNote = note.trim();
    if (trimmedNote.length > Account.noteMaxLength) {
      return _noteTooLong('Account create rejected: note has ${trimmedNote.length} chars');
    }
    final startMs = DayDate.parseToMs(startDate);
    if (startMs == null) {
      return _invalid(DateStrings.invalidDate(startDate), 'Account create rejected: bad start date "$startDate"');
    }
    if (closingDay != null && !_isValidClosingDay(closingDay)) {
      return _invalidClosingDay(closingDay);
    }
    final account = Account(
      id: newId(),
      name: trimmed,
      iconCode: iconCode,
      colorValue: colorValue,
      note: trimmedNote,
      onBudget: onBudget,
      showInBudget: showInBudget,
      initialBalanceCents: initialBalanceCents,
      startDate: startMs,
      closingDay: closingDay,
    );
    return runWrite(_log, 'Account create ${account.id}', () => _store.accounts.save(account));
  }

  OpResult<Account> update(
    String id, {
    String? name,
    int? initialBalanceCents,
    int? iconCode,
    int? colorValue,
    String? note,
    bool? showInBudget,
  }) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    final trimmed = name?.trim();
    if (trimmed != null && trimmed.isEmpty) {
      return _invalid(AccountStrings.nameEmpty, 'Account update $id rejected: empty name');
    }
    if (trimmed != null && trimmed.length > Account.nameMaxLength) {
      return _nameTooLong('Account update $id rejected: name has ${trimmed.length} chars');
    }
    if (trimmed != null && trimmed != account.name && _isNameTaken(trimmed, account.onBudget, excludeId: id)) {
      return _invalid(AccountStrings.nameDuplicate, 'Account update $id rejected: duplicate name "$trimmed"');
    }
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.length > Account.noteMaxLength) {
      return _noteTooLong('Account update $id rejected: note has ${trimmedNote.length} chars');
    }
    if (account.archived && initialBalanceCents != null && initialBalanceCents != account.initialBalanceCents) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AccountStrings.archivedBalanceLocked,
        detail: 'Account update $id rejected: initial balance of an archived account',
      );
    }
    return runWrite(
      _log,
      'Account update $id',
      () => _store.accounts.save(
        account.copyWith(
          name: trimmed,
          initialBalanceCents: initialBalanceCents,
          iconCode: iconCode,
          colorValue: colorValue,
          note: trimmedNote,
          showInBudget: showInBudget,
        ),
      ),
    );
  }

  OpResult<Account> setClosingDay(String id, int? closingDay) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    if (closingDay != null && !_isValidClosingDay(closingDay)) {
      return _invalidClosingDay(closingDay);
    }
    final updated = Account(
      id: account.id,
      name: account.name,
      iconCode: account.iconCode,
      colorValue: account.colorValue,
      note: account.note,
      onBudget: account.onBudget,
      showInBudget: account.showInBudget,
      initialBalanceCents: account.initialBalanceCents,
      startDate: account.startDate,
      closingDay: closingDay,
      reconciledThrough: account.reconciledThrough,
      assetSplit: account.assetSplit,
      archived: account.archived,
      deleted: account.deleted,
    );
    return runWrite(_log, 'Account closing day $id', () => _store.accounts.save(updated));
  }

  OpResult<Account> setAssetClasses(String id, List<String> assetClasses) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    if (account.onBudget) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AssetStrings.investmentsOnly,
        detail: 'Asset classes rejected: account $id is on budget',
      );
    }
    final parsed = AssetSplitParser(_log).parseClasses(assetClasses);
    final split = parsed.data;
    if (split == null) {
      return parsed.map((_) => account);
    }
    final balance = balanceCents(account);
    if (split.isMixed && split.totalCents != balance) {
      return _invalid(
        AssetStrings.totalMismatch(Money.formatCurrency(split.totalCents), Money.formatCurrency(balance)),
        'Asset classes of $id rejected: total ${split.totalCents}, balance $balance',
      );
    }
    return runWrite(
      _log,
      'Account asset classes $id',
      () => _store.accounts.save(account.copyWith(assetSplit: split.normalized)),
    );
  }

  OpResult<Account> archive(String id) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    final balance = balanceCents(account);
    if (balance != 0) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AccountStrings.archiveBalanceNotZero,
        detail: 'Account archive $id rejected: balance $balance',
      );
    }
    if (_store.stagedTransactions.list(accountId: id).isNotEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.objectInUse,
        message: AccountStrings.archiveStagedRows,
        detail: 'Account archive $id rejected: staged transactions',
      );
    }
    final now = DateTime.now();
    final laterPeriods = _store.categoryPeriods.query(
      'deleted = 0 AND category_id = ? AND year * ${BudgetMonth.monthsInYear} + month > ?',
      [id, BudgetMonth(year: now.year, month: now.month).sortKey],
    );
    return runWrite(
      _log,
      'Account archive $id with ${laterPeriods.length} later periods',
      () => _store.database.transaction(() {
        for (final period in laterPeriods) {
          _store.categoryPeriods.softDelete(period.id);
        }
        return _store.accounts.save(account.copyWith(archived: true));
      }),
    );
  }

  OpResult<Account> restore(String id) {
    final account = _active(id);
    if (account == null) {
      return _notFound(id);
    }
    return runWrite(_log, 'Account restore $id', () => _store.accounts.save(account.copyWith(archived: false)));
  }

  OpResult<void> delete(String id) {
    if (_active(id) == null) {
      return _notFound(id);
    }
    final used = _store.transactions.query('deleted = 0 AND (account_id = ? OR transfer_account_id = ?) LIMIT 1', [
      id,
      id,
    ]);
    if (used.isNotEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.objectInUse,
        message: AccountStrings.inUse,
        detail: 'Account delete $id rejected: referenced by transactions',
      );
    }
    return runWrite(_log, 'Account delete $id', () {
      _store.accounts.softDelete(id);
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Account? _active(String id) {
    final account = _store.accounts.getById(id);
    return account == null || account.deleted ? null : account;
  }

  bool _isNameTaken(String name, bool onBudget, {String? excludeId}) {
    final normalized = name.toLowerCase();
    return list().any(
      (account) =>
          account.name.toLowerCase() == normalized && account.onBudget == onBudget && account.id != excludeId,
    );
  }

  bool _isValidClosingDay(int day) => day >= closingDayMin && day <= closingDayMax;

  OpResult<T> _notFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AccountStrings.notFound,
    detail: 'Account $id not found or deleted',
  );

  NetWorth _netWorthOf(List<Account> accounts, int Function(Account account) balanceOf) => NetWorth(
    onBudgetCents: accounts.where((account) => account.onBudget).fold(0, (sum, account) => sum + balanceOf(account)),
    offBudgetCents: accounts.where((account) => !account.onBudget).fold(0, (sum, account) => sum + balanceOf(account)),
  );

  AccountPerformance _performanceOf(Account account) {
    final now = DateTime.now();
    final start = BudgetMonth.forDate(account.startDate);
    var end = _latest(start, BudgetMonth(year: now.year, month: now.month));
    final transfers = <BudgetMonth, int>{};
    final gains = <BudgetMonth, int>{};
    for (final transaction in _store.transactions.query('deleted = 0 AND account_id = ?', [account.id])) {
      final month = _latest(start, BudgetMonth.forDate(transaction.dateOccurred));
      final totals = transaction.isTransfer ? transfers : gains;
      totals[month] = (totals[month] ?? 0) + transaction.amountCents;
      end = _latest(end, month);
    }

    final months = <PerformanceMonth>[];
    var putInCents = account.initialBalanceCents;
    var valueCents = account.initialBalanceCents;
    for (var month = start; month.sortKey <= end.sortKey; month = month.next()) {
      final transfersCents = transfers[month] ?? 0;
      final gainCents = gains[month] ?? 0;
      putInCents += transfersCents;
      valueCents += transfersCents + gainCents;
      months.add(
        PerformanceMonth(
          month: month,
          transfersCents: transfersCents,
          gainCents: gainCents,
          putInCents: putInCents,
          valueCents: valueCents,
        ),
      );
    }
    return AccountPerformance(months: months);
  }

  AccountGains _gainsOf(Account account, int year) {
    final monthCents = List.filled(BudgetMonth.monthsInYear, 0);
    for (final row in _performanceOf(account).months) {
      if (row.month.year == year) monthCents[row.month.month - 1] = row.gainCents;
    }
    return AccountGains(accountName: account.name, monthCents: monthCents);
  }

  BudgetMonth _latest(BudgetMonth a, BudgetMonth b) => a.sortKey >= b.sortKey ? a : b;

  int _monthStartMs(int year, int month) => DateTime.utc(year, month).millisecondsSinceEpoch;

  OpResult<T> _nameTooLong<T>(String detail) => _invalid(AccountStrings.nameTooLong(Account.nameMaxLength), detail);

  OpResult<T> _noteTooLong<T>(String detail) => _invalid(AccountStrings.noteTooLong(Account.noteMaxLength), detail);

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);

  OpResult<T> _invalidClosingDay<T>(int closingDay) => _invalid(
    AccountStrings.closingDayInvalid(closingDayMin, closingDayMax),
    'Account rejected: closing day $closingDay out of range',
  );
}
