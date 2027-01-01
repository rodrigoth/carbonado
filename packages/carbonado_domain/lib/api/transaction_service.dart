import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Transaction service
// ---------------------------------------------------------------------------

class TransactionService {
  final LocalStore _store;
  final LogService _log;

  TransactionService(this._store, this._log);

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
    if (account.archived) {
      return _accountArchived(accountId);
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
      () => _store.transactions.save(transaction),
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
    if (from.archived) {
      return _accountArchived(fromAccountId);
    }
    final to = _activeAccount(toAccountId);
    if (to == null) {
      return _accountNotFound(toAccountId);
    }
    if (to.archived) {
      return _accountArchived(toAccountId);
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
      );
    }

    return runWrite(
      _log,
      'Transfer create $fromId -> $toId',
      () => _store.database.transaction(
        () => [
          _store.transactions.save(side(from, to, fromId, toId, -amountCents, fromImportFingerprint)),
          _store.transactions.save(side(to, from, toId, fromId, amountCents, toImportFingerprint)),
        ],
      ),
    ).withWarning(_backdatedWarning([from, to], dateMs));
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
    if (amountCents == 0) {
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
    if ((changesAmount || changesDate) && isLocked(transaction)) {
      return _locked(id);
    }

    final account = _store.accounts.getById(transaction.accountId)!;
    final pairAccount = pair == null ? null : _store.accounts.getById(pair.accountId)!;
    if (changesAmount && (account.archived || (pairAccount?.archived ?? false))) {
      return _archivedBalanceLocked(id);
    }
    if (categoryId != null) {
      final allowed = pairAccount == null ? account.onBudget : account.onBudget != pairAccount.onBudget;
      final categoryFailure = _checkCategory<Transaction>(
        allowed: allowed,
        mandatory: false,
        categoryId: categoryId,
        currentCategoryId: transaction.categoryId ?? pair?.categoryId,
      );
      if (categoryFailure != null) {
        return categoryFailure;
      }
    }

    Transaction edit(Transaction row, Account rowAccount, int? amount, int? rowDateMs) {
      final month =
          override ??
          (changesDate
              ? BudgetMonth.forDate(dateMs, closingDay: rowAccount.closingDay)
              : BudgetMonth(year: row.budgetYear, month: row.budgetMonth));
      return row.copyWith(
        amountCents: amount,
        dateOccurred: rowDateMs,
        categoryId: rowAccount.onBudget ? categoryId : null,
        payee: payee?.trim(),
        notes: notes?.trim(),
        budgetMonth: month.month,
        budgetYear: month.year,
      );
    }

    return runWrite(
      _log,
      'Transaction update $id',
      () => _store.database.transaction(() {
        if (pair != null) {
          _store.transactions.save(edit(pair, pairAccount!, amountCents == null ? null : -amountCents, null));
        }
        return _store.transactions.save(edit(transaction, account, amountCents, dateMs));
      }),
    ).withWarning(changesDate ? _backdatedWarning([account], dateMs) : null);
  }

  OpResult<void> delete(String id) {
    final transaction = _activeTransaction(id);
    if (transaction == null) {
      return _transactionNotFound(id);
    }
    if (isLocked(transaction)) {
      return _locked(id);
    }
    final pair = _pairOf(transaction);
    if (_isInArchivedAccount(transaction) || (pair != null && _isInArchivedAccount(pair))) {
      return _archivedBalanceLocked(id);
    }
    return runWrite(
      _log,
      'Transaction delete $id',
      () => _store.database.transaction(() {
        _store.transactions.softDelete(transaction.id);
        if (pair != null) {
          _store.transactions.softDelete(pair.id);
        }
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Validation helpers
  // ---------------------------------------------------------------------------

  OpResult<T>? _checkCategory<T>({
    required bool allowed,
    required bool mandatory,
    required String? categoryId,
    String? currentCategoryId,
  }) {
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
      if (category.archived && categoryId != currentCategoryId) {
        return failWithLog(
          _log,
          code: OpErrorCode.notAllowed,
          message: CategoryStrings.archived,
          detail: 'Rejected: category $categoryId archived',
        );
      }
    }
    return null;
  }

  String? _backdatedWarning(List<Account> accounts, int dateMs) {
    for (final account in accounts) {
      final through = account.reconciledThrough;
      if (through != null && dateMs <= through) {
        return TransactionStrings.backdated(account.name, DayDate.format(through));
      }
    }
    return null;
  }

  BudgetMonth? _parseOverride(String? budgetMonth) => budgetMonth == null ? null : BudgetMonth.tryParse(budgetMonth);

  Account? _activeAccount(String id) {
    final account = _store.accounts.getById(id);
    return account == null || account.deleted ? null : account;
  }

  bool _isInArchivedAccount(Transaction transaction) => _store.accounts.getById(transaction.accountId)!.archived;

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

  OpResult<T> _accountArchived<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: AccountStrings.archived,
    detail: 'Transaction rejected: account $id archived',
  );

  OpResult<T> _archivedBalanceLocked<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: AccountStrings.archivedBalanceLocked,
    detail: 'Transaction $id rejected: changes the balance of an archived account',
  );

  OpResult<T> _transactionNotFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: TransactionStrings.notFound,
    detail: 'Transaction $id not found or deleted',
  );

  OpResult<T> _locked<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: TransactionStrings.locked,
    detail: 'Transaction $id rejected: reconciled',
  );
}
