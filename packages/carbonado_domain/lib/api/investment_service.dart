import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/dto/investment/investment_balance.dart';
import 'package:carbonado_domain/dto/investment/investment_position.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Investment service
// ---------------------------------------------------------------------------

class InvestmentService {
  static const Set<AccountType> sellableTypes = {AccountType.pea, AccountType.peaPme, AccountType.cto};
  static const String _idSeparator = ':';
  static final RegExp _isinPattern = RegExp(r'^[A-Z]{2}[A-Z0-9]{9}[0-9]$');

  final LocalStore _store;
  final LogService _log;
  final DateTime Function() _now;

  InvestmentService(this._store, this._log, {this._now = DateTime.now});

  static List<String> get assetClasses => [for (final assetClass in AssetClass.values) assetClass.name];

  // ---------------------------------------------------------------------------
  // Holdings
  // ---------------------------------------------------------------------------

  List<Investment> list(String accountId) =>
      _store.investments.query('deleted = 0 AND account_id = ? ORDER BY name COLLATE NOCASE', [accountId]);

  OpResult<Investment> create({
    required String accountId,
    required String name,
    required String assetClass,
    String isin = '',
  }) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    if (account.onBudget) {
      return _notAllowed(InvestmentStrings.accountOnBudget, 'Holding create rejected: account $accountId is on budget');
    }
    return _saveHolding(id: newId(), accountId: accountId, name: name, assetClass: assetClass, isin: isin);
  }

  OpResult<Investment> update(String id, {String? name, String? assetClass, String? isin}) {
    final investment = _active(id);
    if (investment == null) {
      return _notFound(id);
    }
    return _saveHolding(
      id: id,
      accountId: investment.accountId,
      name: name ?? investment.name,
      assetClass: assetClass ?? investment.assetClass.name,
      isin: isin ?? investment.isin ?? '',
    );
  }

  OpResult<void> delete(String id) {
    final investment = _active(id);
    if (investment == null) {
      return _notFound(id);
    }
    final account = _store.accounts.getById(investment.accountId)!;
    final amounts = _store.investmentAmounts.query('deleted = 0 AND investment_id = ? ORDER BY year, month', [id]);
    final from = amounts.isEmpty ? null : _monthOf(amounts.first);
    if (from != null && _isLockedFrom(account, from)) {
      return _locked(account, from);
    }
    return runWrite(
      _log,
      'Holding delete $id',
      () => _store.database.transaction(() {
        for (final amount in amounts) {
          _store.investmentAmounts.softDelete(amount.id);
        }
        _store.investments.softDelete(id);
        if (from != null) _updateAdjustments(account, from);
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Monthly amounts
  // ---------------------------------------------------------------------------

  OpResult<List<InvestmentPosition>> listMonth({
    required String accountId,
    required String month,
    bool includeSold = false,
  }) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return _invalidMonth(month);
    }
    final amounts = _store.investmentAmounts.byAccount(accountId);
    return OpResult.okData([
      for (final investment in list(accountId))
        if (_position(investment, amounts, budgetMonth) case final position
            when includeSold || _isShown(account, position, budgetMonth))
          position,
    ]);
  }

  OpResult<InvestmentBalance> preview({
    required String accountId,
    required String month,
    required List<InvestmentAmountInput> amounts,
  }) => _withAmounts(
    accountId: accountId,
    month: month,
    amounts: amounts,
    action: (account, budgetMonth, rows) => OpResult.okData(_balance(account, budgetMonth, rows)),
  );

  OpResult<InvestmentBalance> save({
    required String accountId,
    required String month,
    required List<InvestmentAmountInput> amounts,
  }) => _withAmounts(accountId: accountId, month: month, amounts: amounts, action: _saveAmounts);

  OpResult<InvestmentBalance> sell({
    required String investmentId,
    required String month,
    required int receivedCents,
    bool sellAll = true,
  }) {
    final investment = _active(investmentId);
    if (investment == null) {
      return _notFound(investmentId);
    }
    final account = _store.accounts.getById(investment.accountId)!;
    if (!sellableTypes.contains(account.accountType) || investment.assetClass == AssetClass.cash) {
      return _notAllowed(InvestmentStrings.sellNotAvailable, 'Sell rejected: holding $investmentId in ${account.id}');
    }
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return _invalidMonth(month);
    }
    if (receivedCents <= 0) {
      return _invalid(InvestmentStrings.sellAmountNotPositive, 'Sell rejected: received $receivedCents');
    }
    final known = _store.investmentAmounts.byAccount(account.id);
    final ownedCents = _amountAt(investmentId, known, budgetMonth)?.amountCents ?? 0;
    if (ownedCents == 0) {
      return _invalid(InvestmentStrings.sellNothingOwned, 'Sell rejected: $investmentId is at 0 in $month');
    }
    if (!sellAll && receivedCents >= ownedCents) {
      return _invalid(InvestmentStrings.sellTooMuch, 'Sell rejected: received $receivedCents of $ownedCents');
    }
    final holdings = list(account.id);
    final savedCash = holdings.where((holding) => holding.assetClass == AssetClass.cash).firstOrNull;
    final hasLaterAmounts = known.any(
      (amount) =>
          (amount.investmentId == investmentId || amount.investmentId == savedCash?.id) &&
          _monthOf(amount).sortKey > budgetMonth.sortKey,
    );
    if (hasLaterAmounts) {
      return _invalid(InvestmentStrings.sellLaterAmounts, 'Sell rejected: amounts of $investmentId after $month');
    }
    final isCashNameTaken = holdings.any(
      (holding) => holding.name.toLowerCase() == InvestmentStrings.cashName.toLowerCase(),
    );
    final cash =
        savedCash ??
        Investment(
          id: newId(),
          accountId: account.id,
          name: isCashNameTaken ? InvestmentStrings.cashNameOf(account.name) : InvestmentStrings.cashName,
          assetClass: AssetClass.cash,
        );
    final cashCents = _amountAt(cash.id, known, budgetMonth)?.amountCents ?? 0;
    return _checkMonth(account, budgetMonth) ??
        _saveAmounts(account, budgetMonth, [
          _row(investmentId, budgetMonth, sellAll ? 0 : ownedCents - receivedCents),
          _row(cash.id, budgetMonth, cashCents + receivedCents),
        ], newHolding: savedCash == null ? cash : null);
  }

  // ---------------------------------------------------------------------------
  // Balance and adjustments
  // ---------------------------------------------------------------------------

  InvestmentBalance _balance(Account account, BudgetMonth month, List<InvestmentAmount> rows) {
    final replaced = {for (final row in rows) row.id};
    final amounts = [
      for (final amount in _store.investmentAmounts.byAccount(account.id))
        if (!replaced.contains(amount.id)) amount,
      ...rows,
    ];
    return InvestmentBalance(
      currentBalanceCents: _balanceThrough(account, _entryDate(month)),
      newBalanceCents: _totalAt(amounts, month),
    );
  }

  OpResult<InvestmentBalance> _saveAmounts(
    Account account,
    BudgetMonth month,
    List<InvestmentAmount> rows, {
    Investment? newHolding,
  }) {
    if (_isLockedFrom(account, month)) {
      return _locked(account, month);
    }
    final balance = _balance(account, month, rows);
    final through = account.reconciledThrough;
    return runWrite(
      _log,
      'Holding amounts save ${account.id} $month',
      () => _store.database.transaction(() {
        if (newHolding != null) _store.investments.save(newHolding);
        rows.forEach(_store.investmentAmounts.save);
        _updateAdjustments(account, month, entered: month);
        return balance;
      }),
    ).withWarning(
      through != null && _entryDate(month) <= through
          ? TransactionStrings.backdated(account.name, DayDate.format(through))
          : null,
    );
  }

  void _updateAdjustments(Account account, BudgetMonth from, {BudgetMonth? entered}) {
    final amounts = _store.investmentAmounts.byAccount(account.id);
    final withAmounts = {for (final amount in amounts) _monthOf(amount)};
    for (var month = from; month.sortKey <= _currentMonth.sortKey; month = month.next()) {
      final existing = _adjustment(account, month);
      if (existing == null && !withAmounts.contains(month)) continue;
      final dateMs = existing == null || month == entered ? _entryDate(month) : existing.dateOccurred;
      final existingCents = existing == null || existing.deleted || existing.dateOccurred > dateMs
          ? 0
          : existing.amountCents;
      final amountCents = withAmounts.contains(month)
          ? _totalAt(amounts, month) - _balanceThrough(account, dateMs) + existingCents
          : 0;
      _store.transactions.save(
        Transaction(
          id: _adjustmentId(account, month),
          accountId: account.id,
          payee: InvestmentStrings.adjustmentPayee,
          notes: existing?.notes ?? '',
          amountCents: amountCents,
          dateOccurred: dateMs,
          budgetMonth: month.month,
          budgetYear: month.year,
          isSystem: true,
          deleted: amountCents == 0,
        ),
      );
    }
  }

  Transaction? _adjustment(Account account, BudgetMonth month) =>
      _store.transactions.getById(_adjustmentId(account, month));

  String _adjustmentId(Account account, BudgetMonth month) =>
      sha256.convert(utf8.encode('${account.id}$_idSeparator$month')).toString();

  bool _isLockedFrom(Account account, BudgetMonth from) {
    for (var month = from; month.sortKey <= _currentMonth.sortKey; month = month.next()) {
      final adjustment = _adjustment(account, month);
      if (adjustment != null && !adjustment.deleted && adjustment.isReconciled) return true;
    }
    return false;
  }

  int _balanceThrough(Account account, int dateMs) =>
      account.initialBalanceCents + _store.transactions.sumThrough(account.id, dateMs);

  int _totalAt(List<InvestmentAmount> amounts, BudgetMonth month) => {
    for (final amount in amounts) amount.investmentId,
  }.fold(0, (total, id) => total + (_amountAt(id, amounts, month)?.amountCents ?? 0));

  InvestmentAmount? _amountAt(String investmentId, List<InvestmentAmount> amounts, BudgetMonth month) {
    InvestmentAmount? latest;
    for (final amount in amounts) {
      if (amount.investmentId != investmentId || _monthOf(amount).sortKey > month.sortKey) continue;
      if (latest == null || _monthOf(amount).sortKey > _monthOf(latest).sortKey) latest = amount;
    }
    return latest;
  }

  // ---------------------------------------------------------------------------
  // Months
  // ---------------------------------------------------------------------------

  int get _today {
    final now = _now();
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
  }

  BudgetMonth get _currentMonth => BudgetMonth.forDate(_today);

  int _entryDate(BudgetMonth month) => min(_today, DateTime.utc(month.year, month.month + 1, 0).millisecondsSinceEpoch);

  BudgetMonth _monthOf(InvestmentAmount amount) => BudgetMonth(year: amount.year, month: amount.month);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<Investment> _saveHolding({
    required String id,
    required String accountId,
    required String name,
    required String assetClass,
    required String isin,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return _invalid(InvestmentStrings.nameEmpty, 'Holding $id rejected: empty name');
    }
    if (trimmed.length > Investment.nameMaxLength) {
      return _invalid(
        InvestmentStrings.nameTooLong(Investment.nameMaxLength),
        'Holding $id rejected: name has ${trimmed.length} chars',
      );
    }
    if (list(accountId).any((other) => other.id != id && other.name.toLowerCase() == trimmed.toLowerCase())) {
      return _invalid(InvestmentStrings.nameDuplicate, 'Holding $id rejected: duplicate name "$trimmed"');
    }
    final parsedClass = AssetClass.values.asNameMap()[assetClass.trim()];
    if (parsedClass == null) {
      return _invalid(
        InvestmentStrings.unknownAssetClass(assetClass, assetClasses),
        'Holding $id rejected: unknown asset class "$assetClass"',
      );
    }
    final parsedIsin = isin.trim().toUpperCase();
    if (parsedIsin.isNotEmpty && !_isinPattern.hasMatch(parsedIsin)) {
      return _invalid(InvestmentStrings.isinInvalid(isin), 'Holding $id rejected: bad ISIN "$isin"');
    }
    final investment = Investment(
      id: id,
      accountId: accountId,
      name: trimmed,
      assetClass: parsedClass,
      isin: parsedIsin.isEmpty ? null : parsedIsin,
    );
    return runWrite(_log, 'Holding save $id', () => _store.investments.save(investment));
  }

  OpResult<InvestmentBalance> _withAmounts({
    required String accountId,
    required String month,
    required List<InvestmentAmountInput> amounts,
    required OpResult<InvestmentBalance> Function(Account account, BudgetMonth month, List<InvestmentAmount> rows)
    action,
  }) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return _invalidMonth(month);
    }
    if (amounts.isEmpty) {
      return _invalid(InvestmentStrings.amountsEmpty, 'Holding amounts rejected: no amount for $accountId');
    }
    if ({for (final amount in amounts) amount.investmentId}.length != amounts.length) {
      return _invalid(InvestmentStrings.amountsDuplicate, 'Holding amounts rejected: a holding is given twice');
    }
    for (final amount in amounts) {
      if (_active(amount.investmentId)?.accountId != accountId) {
        return _notFound(amount.investmentId);
      }
      if (amount.amountCents < 0) {
        return _invalid(InvestmentStrings.amountNegative, 'Holding amounts rejected: ${amount.amountCents}');
      }
    }
    return _checkMonth(account, budgetMonth) ??
        action(account, budgetMonth, [
          for (final amount in amounts) _row(amount.investmentId, budgetMonth, amount.amountCents),
        ]);
  }

  InvestmentAmount _row(String investmentId, BudgetMonth month, int amountCents) => InvestmentAmount(
    id: '$investmentId$_idSeparator$month',
    investmentId: investmentId,
    month: month.month,
    year: month.year,
    amountCents: amountCents,
  );

  InvestmentPosition _position(Investment investment, List<InvestmentAmount> amounts, BudgetMonth month) {
    final amount = _amountAt(investment.id, amounts, month);
    return InvestmentPosition(
      investment: investment,
      amountCents: amount?.amountCents,
      amountMonth: amount == null ? null : _monthOf(amount),
    );
  }

  bool _isShown(Account account, InvestmentPosition position, BudgetMonth month) =>
      !position.isSold ||
      position.amountMonth == month ||
      (position.investment.assetClass == AssetClass.cash && sellableTypes.contains(account.accountType));

  Account? _activeAccount(String id) {
    final account = _store.accounts.getById(id);
    return account == null || account.deleted ? null : account;
  }

  Investment? _active(String id) {
    final investment = _store.investments.getById(id);
    return investment == null || investment.deleted || _activeAccount(investment.accountId) == null ? null : investment;
  }

  // ---------------------------------------------------------------------------
  // Failure helpers
  // ---------------------------------------------------------------------------

  OpResult<T>? _checkMonth<T>(Account account, BudgetMonth month) {
    if (month.sortKey > _currentMonth.sortKey) {
      return _invalid(InvestmentStrings.monthInFuture('$month'), 'Holding amounts rejected: $month is in the future');
    }
    final start = BudgetMonth.forDate(account.startDate);
    if (month.sortKey < start.sortKey) {
      return _invalid(
        InvestmentStrings.monthBeforeStart('$month', '$start'),
        'Holding amounts rejected: $month is before $start',
      );
    }
    return null;
  }

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);

  OpResult<T> _notAllowed<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.notAllowed, message: message, detail: detail);

  OpResult<T> _locked<T>(Account account, BudgetMonth month) => _notAllowed(
    InvestmentStrings.monthLocked,
    'Holding amounts of ${account.id} rejected: an adjustment from $month is reconciled',
  );

  OpResult<T> _invalidMonth<T>(String month) =>
      _invalid(DateStrings.invalidBudgetMonth(month), 'Holding amounts rejected: bad month "$month"');

  OpResult<T> _accountNotFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AccountStrings.notFound,
    detail: 'Holding rejected: account $id not found or deleted',
  );

  OpResult<T> _notFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: InvestmentStrings.notFound,
    detail: 'Holding $id not found, deleted or in another account',
  );
}
