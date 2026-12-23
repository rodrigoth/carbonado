import 'package:carbonado_domain/api/investment_adjustments.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Account service
// ---------------------------------------------------------------------------

class AccountService {
  static const int closingDayMin = 1;
  static const int closingDayMax = 31;

  final LocalStore _store;
  final LogService _log;
  final InvestmentAdjustments _adjustments;

  AccountService(this._store, this._log) : _adjustments = InvestmentAdjustments(_store);

  static List<String> get types => [for (final type in AccountType.values) type.name];

  List<Account> list() => _store.accounts.getAll();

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
    String? accountType,
    String? institution,
    String? owner,
    String? openingDate,
    int? priorDepositsCents,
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
    final detailsFailure = _checkDetails<Account>(
      accountType: accountType,
      institution: institution,
      owner: owner,
      openingDate: openingDate,
      priorDepositsCents: priorDepositsCents,
    );
    if (detailsFailure != null) {
      return detailsFailure;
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
      accountType: _typeOf(accountType),
      institution: institution?.trim(),
      owner: owner?.trim(),
      openingDate: openingDate == null ? null : DayDate.parseToMs(openingDate),
      priorDepositsCents: priorDepositsCents,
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
    String? accountType,
    String? institution,
    String? owner,
    String? openingDate,
    int? priorDepositsCents,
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
    final detailsFailure = _checkDetails<Account>(
      accountType: accountType,
      institution: institution,
      owner: owner,
      openingDate: openingDate,
      priorDepositsCents: priorDepositsCents,
    );
    if (detailsFailure != null) {
      return detailsFailure;
    }
    return runWrite(
      _log,
      'Account update $id',
      () => _store.database.transaction(() {
        final saved = _store.accounts.save(
          account.copyWith(
            name: trimmed,
            initialBalanceCents: initialBalanceCents,
            iconCode: iconCode,
            colorValue: colorValue,
            note: trimmedNote,
            showInBudget: showInBudget,
            accountType: _typeOf(accountType),
            institution: institution?.trim(),
            owner: owner?.trim(),
            openingDate: openingDate == null ? null : DayDate.parseToMs(openingDate),
            priorDepositsCents: priorDepositsCents,
          ),
        );
        _adjustments.recalculate(saved);
        return saved;
      }),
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
      accountType: account.accountType,
      openingDate: account.openingDate,
      priorDepositsCents: account.priorDepositsCents,
      institution: account.institution,
      owner: account.owner,
      deleted: account.deleted,
    );
    return runWrite(_log, 'Account closing day $id', () => _store.accounts.save(updated));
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

  AccountType? _typeOf(String? accountType) => AccountType.values.asNameMap()[accountType?.trim()];

  OpResult<T>? _checkDetails<T>({
    required String? accountType,
    required String? institution,
    required String? owner,
    required String? openingDate,
    required int? priorDepositsCents,
  }) {
    if (accountType != null && _typeOf(accountType) == null) {
      return _invalid(AccountStrings.unknownType(accountType, types), 'Account rejected: unknown type "$accountType"');
    }
    if (openingDate != null && DayDate.parseToMs(openingDate) == null) {
      return _invalid(DateStrings.invalidDate(openingDate), 'Account rejected: bad opening date "$openingDate"');
    }
    if (priorDepositsCents != null && priorDepositsCents < 0) {
      return _invalid(AccountStrings.priorDepositsNegative, 'Account rejected: earlier deposits $priorDepositsCents');
    }
    for (final detail in [?institution, ?owner]) {
      if (detail.trim().length > Account.detailMaxLength) {
        return _invalid(
          AccountStrings.detailTooLong(Account.detailMaxLength),
          'Account rejected: institution or owner has ${detail.trim().length} chars',
        );
      }
    }
    return null;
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
