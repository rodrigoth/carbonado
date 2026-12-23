import 'package:carbonado_domain/api/investment_adjustments.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_transfers.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Transaction service
// ---------------------------------------------------------------------------

class TransactionService {
  static const String _warningSeparator = '\n';

  final LocalStore _store;
  final LogService _log;
  final InvestmentAdjustments _adjustments;
  late final InvestmentTransfers _transfers = InvestmentTransfers(_store, _adjustments);

  TransactionService(this._store, this._log, {DateTime Function() now = DateTime.now})
    : _adjustments = InvestmentAdjustments(_store, now: now);

  List<Transaction> list() => _store.transactions.query('deleted = 0 ORDER BY date_occurred', const []);

  List<Transaction> listByAccount(String accountId) =>
      _store.transactions.query('deleted = 0 AND account_id = ? ORDER BY date_occurred', [accountId]);

  bool isLocked(Transaction transaction) =>
      transaction.isReconciled || (_pairOf(transaction)?.isReconciled ?? false);

  OpResult<Transaction> create({
    required String accountId,
    required int amountCents,
    required String date,
    String? categoryId,
    String payee = '',
    String notes = '',
    String? budgetMonth,
    String? importFingerprint,
  }) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    if (amountCents == 0) {
      return _invalid(TransactionStrings.amountZero, 'Transaction create rejected: zero amount');
    }
    final dateMs = DayDate.parseToMs(date);
    if (dateMs == null) {
      return _invalidDate(date);
    }
    final override = _parseOverride(budgetMonth);
    if (budgetMonth != null && override == null) {
      return _invalidBudgetMonth(budgetMonth);
    }
    final categoryFailure = _checkCategory<Transaction>(
      allowed: account.onBudget,
      mandatory: account.onBudget,
      categoryId: categoryId,
    );
    if (categoryFailure != null) {
      return categoryFailure;
    }

    final month = override ?? BudgetMonth.forDate(dateMs, closingDay: account.closingDay);
    final transaction = Transaction(
      id: newId(),
      accountId: account.id,
      categoryId: categoryId,
      payee: payee.trim(),
      amountCents: amountCents,
      notes: notes.trim(),
      dateOccurred: dateMs,
      budgetMonth: month.month,
      budgetYear: month.year,
      importFingerprint: importFingerprint,
    );
    return runWrite(
      _log,
      'Transaction create ${transaction.id}',
      () => _store.database.transaction(() {
        final saved = _store.transactions.save(transaction);
        _adjustments.recalculate(account);
        return saved;
      }),
    ).withWarning(_backdatedWarning([account], dateMs));
  }

  OpResult<List<Transaction>> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amountCents,
    required String date,
    String? categoryId,
    String payee = '',
    String notes = '',
    String? budgetMonth,
    String? fromImportFingerprint,
    String? toImportFingerprint,
  }) {
    if (fromAccountId == toAccountId) {
      return _invalid(TransactionStrings.sameAccount, 'Transfer rejected: same account $fromAccountId');
    }
    final from = _activeAccount(fromAccountId);
    if (from == null) {
      return _accountNotFound(fromAccountId);
    }
    final to = _activeAccount(toAccountId);
    if (to == null) {
      return _accountNotFound(toAccountId);
    }
    if (amountCents <= 0) {
      return _invalid(TransactionStrings.transferAmountNotPositive, 'Transfer rejected: amount $amountCents');
    }
    final dateMs = DayDate.parseToMs(date);
    if (dateMs == null) {
      return _invalidDate(date);
    }
    final override = _parseOverride(budgetMonth);
    if (budgetMonth != null && override == null) {
      return _invalidBudgetMonth(budgetMonth);
    }
    final categoryFailure = _checkCategory<List<Transaction>>(
      allowed: from.onBudget != to.onBudget,
      mandatory: false,
      categoryId: categoryId,
    );
    if (categoryFailure != null) {
      return categoryFailure;
    }
    final isImported = fromImportFingerprint != null || toImportFingerprint != null;
    final isTooMuch = _exceedsAvailable(from, amountCents, dateMs);
    if (!isImported && isTooMuch) {
      return _balanceTooLow(from, amountCents, dateMs);
    }

    final fromId = newId();
    final toId = newId();

    Transaction side(Account account, Account other, String id, String pairId, int amount, String? fingerprint) {
      final month = override ?? BudgetMonth.forDate(dateMs, closingDay: account.closingDay);
      return Transaction(
        id: id,
        accountId: account.id,
        transferAccountId: other.id,
        transferTransactionId: pairId,
        categoryId: account.onBudget ? categoryId : null,
        payee: payee.trim(),
        amountCents: amount,
        notes: notes.trim(),
        dateOccurred: dateMs,
        budgetMonth: month.month,
        budgetYear: month.year,
        importFingerprint: fingerprint,
        investmentId: _transfers.move(account, dateMs: dateMs, cents: amount),
      );
    }

    final isCashTooLow = isTooMuch && _transfers.availableCash(from, dateMs) != null;
    final result = runWrite(
      _log,
      'Transfer create $fromId -> $toId',
      () => _store.database.transaction(() {
        final saved = [
          _store.transactions.save(side(from, to, fromId, toId, -amountCents, fromImportFingerprint)),
          _store.transactions.save(side(to, from, toId, fromId, amountCents, toImportFingerprint)),
        ]..forEach(_transfers.recalculate);
        return saved;
      }),
    );
    return result.withWarning(
      _joined([
        if (isCashTooLow) TransactionStrings.amountsOutdated(from.name),
        for (final side in result.data ?? const <Transaction>[])
          if (_transfers.hasLaterAmounts(side))
            TransactionStrings.laterAmounts(_store.accounts.getById(side.accountId)!.name),
        ?_backdatedWarning([from, to], dateMs),
      ]),
    );
  }

  OpResult<Transaction> update(
    String id, {
    int? amountCents,
    String? date,
    String? categoryId,
    String? payee,
    String? notes,
    String? budgetMonth,
  }) {
    final transaction = _activeTransaction(id);
    if (transaction == null) {
      return _transactionNotFound(id);
    }
    final pair = _pairOf(transaction);
    if (amountCents == 0 && transaction.amountCents != 0) {
      return _invalid(TransactionStrings.amountZero, 'Transaction update $id rejected: zero amount');
    }
    final dateMs = date == null ? null : DayDate.parseToMs(date);
    if (date != null && dateMs == null) {
      return _invalidDate(date);
    }
    final override = _parseOverride(budgetMonth);
    if (budgetMonth != null && override == null) {
      return _invalidBudgetMonth(budgetMonth);
    }

    final changesAmount = amountCents != null && amountCents != transaction.amountCents;
    final changesDate = dateMs != null && dateMs != transaction.dateOccurred;
    if ((changesAmount || changesDate) && _adjustments.isAdjustment(transaction)) {
      return _calculated(id);
    }
    if ((changesAmount || changesDate) && isLocked(transaction)) {
      return _locked(id);
    }

    final account = _store.accounts.getById(transaction.accountId)!;
    final pairAccount = pair == null ? null : _store.accounts.getById(pair.accountId)!;
    if (changesAmount && pairAccount != null) {
      final sender = amountCents < 0 ? account : pairAccount;
      final sentCents = transaction.accountId == sender.id ? -transaction.amountCents : transaction.amountCents;
      final sentMs = transaction.accountId == sender.id ? transaction.dateOccurred : pair!.dateOccurred;
      if (amountCents.abs() > sentCents && _exceedsAvailable(sender, amountCents.abs() - sentCents, sentMs)) {
        return _balanceTooLow(sender, amountCents.abs(), sentMs);
      }
    }
    if (categoryId != null) {
      final allowed = pairAccount == null ? account.onBudget : account.onBudget != pairAccount.onBudget;
      final categoryFailure = _checkCategory<Transaction>(allowed: allowed, mandatory: false, categoryId: categoryId);
      if (categoryFailure != null) {
        return categoryFailure;
      }
    }

    Transaction edit(Transaction row, Account rowAccount, int? amount) {
      final month =
          override ??
          (changesDate
              ? BudgetMonth.forDate(dateMs, closingDay: rowAccount.closingDay)
              : BudgetMonth(year: row.budgetYear, month: row.budgetMonth));
      return row.copyWith(
        amountCents: amount,
        categoryId: rowAccount.onBudget ? categoryId : null,
        payee: payee?.trim(),
        notes: notes?.trim(),
        budgetMonth: month.month,
        budgetYear: month.year,
      );
    }

    var isCashEnough = true;
    return runWrite(
      _log,
      'Transaction update $id',
      () => _store.database.transaction(() {
        if (pair != null) {
          final editedPair = edit(pair, pairAccount!, amountCents == null ? null : -amountCents);
          isCashEnough = _transfers.change(pair, editedPair.amountCents - pair.amountCents);
          _transfers.recalculate(_store.transactions.save(editedPair));
        }
        final edited = edit(transaction, account, amountCents);
        isCashEnough = _transfers.change(transaction, edited.amountCents - transaction.amountCents) && isCashEnough;
        final saved = _store.transactions.save(changesDate ? _transfers.reschedule(edited, dateMs) : edited);
        _transfers.recalculate(saved);
        return saved;
      }),
    ).withWarning(
      _joined([
        if (!isCashEnough) TransactionStrings.amountsOutdated((account.onBudget ? pairAccount! : account).name),
        if (changesDate) ?_backdatedWarning([account], dateMs),
      ]),
    );
  }

  OpResult<void> delete(String id) {
    final transaction = _activeTransaction(id);
    if (transaction == null) {
      return _transactionNotFound(id);
    }
    if (_adjustments.isAdjustment(transaction)) {
      return _calculated(id);
    }
    if (isLocked(transaction)) {
      return _locked(id);
    }
    final pair = _pairOf(transaction);
    final outdated = <String>[];
    return runWrite(
      _log,
      'Transaction delete $id',
      () => _store.database.transaction(() {
        for (final side in [transaction, ?pair]) {
          if (!_transfers.change(side, -side.amountCents)) {
            outdated.add(TransactionStrings.amountsOutdated(_store.accounts.getById(side.accountId)!.name));
          }
        }
        _store.transactions.softDelete(transaction.id);
        if (pair != null) {
          _store.transactions.softDelete(pair.id);
        }
        _adjustments.recalculateAccounts({transaction.accountId, ?pair?.accountId});
      }),
    ).withWarning(_joined(outdated));
  }

  // ---------------------------------------------------------------------------
  // Validation helpers
  // ---------------------------------------------------------------------------

  OpResult<T>? _checkCategory<T>({required bool allowed, required bool mandatory, required String? categoryId}) {
    if (!allowed && categoryId != null) {
      return _invalid(TransactionStrings.categoryNotAllowed, 'Rejected: category $categoryId not allowed');
    }
    if (mandatory && categoryId == null) {
      return _invalid(TransactionStrings.categoryRequired, 'Rejected: category missing');
    }
    if (categoryId != null) {
      final category = _store.categories.getById(categoryId);
      if (category == null || category.deleted) {
        return failWithLog(
          _log,
          code: OpErrorCode.notFound,
          message: CategoryStrings.notFound,
          detail: 'Rejected: category $categoryId not found or deleted',
        );
      }
    }
    return null;
  }

  bool _exceedsAvailable(Account account, int sentCents, int dateMs) =>
      !account.onBudget &&
      sentCents > (_transfers.availableCash(account, dateMs) ?? _adjustments.balanceThrough(account, dateMs));

  String? _joined(List<String> warnings) => warnings.isEmpty ? null : warnings.join(_warningSeparator);

  String? _backdatedWarning(List<Account> accounts, int dateMs) {
    for (final account in accounts) {
      final through = account.reconciledThrough;
      if (through != null && dateMs <= through) {
        return TransactionStrings.backdated(account.name, DateStrings.dateOf(through));
      }
    }
    return null;
  }

  BudgetMonth? _parseOverride(String? budgetMonth) => budgetMonth == null ? null : BudgetMonth.tryParse(budgetMonth);

  Account? _activeAccount(String id) {
    final account = _store.accounts.getById(id);
    return account == null || account.deleted ? null : account;
  }

  Transaction? _activeTransaction(String id) {
    final transaction = _store.transactions.getById(id);
    return transaction == null || transaction.deleted ? null : transaction;
  }

  Transaction? _pairOf(Transaction transaction) {
    final pairId = transaction.transferTransactionId;
    return pairId == null ? null : _store.transactions.getById(pairId);
  }

  // ---------------------------------------------------------------------------
  // Failure helpers
  // ---------------------------------------------------------------------------

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);

  OpResult<T> _balanceTooLow<T>(Account account, int amountCents, int dateMs) {
    final cashCents = _transfers.availableCash(account, dateMs);
    if (cashCents != null && InvestmentService.sellableTypes.contains(account.accountType)) {
      return _invalid(
        TransactionStrings.sellFirst(account.name, Money.formatCurrency(cashCents)),
        'Transfer rejected: $amountCents from ${account.id} with cash $cashCents',
      );
    }
    final balanceCents = cashCents ?? _adjustments.balanceThrough(account, dateMs);
    return _invalid(
      TransactionStrings.balanceTooLow(account.name, Money.formatCurrency(balanceCents), DateStrings.dateOf(dateMs)),
      'Transfer rejected: $amountCents from ${account.id} with balance $balanceCents',
    );
  }

  OpResult<T> _invalidDate<T>(String date) =>
      _invalid(DateStrings.invalidDate(date), 'Transaction rejected: bad date "$date"');

  OpResult<T> _invalidBudgetMonth<T>(String budgetMonth) =>
      _invalid(DateStrings.invalidBudgetMonth(budgetMonth), 'Transaction rejected: bad budget month "$budgetMonth"');

  OpResult<T> _accountNotFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AccountStrings.notFound,
    detail: 'Transaction rejected: account $id not found or deleted',
  );

  OpResult<T> _transactionNotFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: TransactionStrings.notFound,
    detail: 'Transaction $id not found or deleted',
  );

  OpResult<T> _calculated<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: InvestmentStrings.adjustmentCalculated,
    detail: 'Transaction $id rejected: adjustment of the holdings',
  );

  OpResult<T> _locked<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: TransactionStrings.locked,
    detail: 'Transaction $id rejected: reconciled',
  );
}
