import 'dart:math';

import 'package:carbonado_domain/api/asset_split_parser.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/asset_split.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Reconciliation service
// ---------------------------------------------------------------------------

class ReconciliationService {
  final LocalStore _store;
  final LogService _log;

  ReconciliationService(this._store, this._log);

  OpResult<ReconciliationResult> reconcile({
    required String accountId,
    required int statementBalanceCents,
    required String statementDate,
    bool adjust = false,
  }) => _reconcile(
    accountId: accountId,
    statementBalanceCents: statementBalanceCents,
    statementDate: statementDate,
    adjust: adjust,
  );

  OpResult<ReconciliationResult> reconcileClasses({
    required String accountId,
    required List<String> assetAmounts,
    required String statementDate,
    bool adjust = false,
  }) {
    final parsed = AssetSplitParser(_log).parseAmounts(assetAmounts);
    final split = parsed.data;
    if (split == null) {
      return OpResult.fail(
        code: parsed.code ?? OpErrorCode.invalidValue,
        message: parsed.message ?? AssetStrings.totalZero,
      );
    }
    return _reconcile(
      accountId: accountId,
      statementBalanceCents: split.totalCents,
      statementDate: statementDate,
      adjust: adjust,
      assetSplit: split.normalized,
    );
  }

  OpResult<Transaction> unlock(String transactionId) {
    final transaction = _store.transactions.getById(transactionId);
    if (transaction == null || transaction.deleted) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: TransactionStrings.notFound,
        detail: 'Unlock rejected: transaction $transactionId not found or deleted',
      );
    }
    final pairId = transaction.transferTransactionId;
    final pair = pairId == null ? null : _store.transactions.getById(pairId);
    return runWrite(
      _log,
      'Unlock $transactionId',
      () => _store.database.transaction(() {
        if (pair != null) {
          _store.transactions.save(pair.copyWith(isReconciled: false));
        }
        return _store.transactions.save(transaction.copyWith(isReconciled: false));
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<ReconciliationResult> _reconcile({
    required String accountId,
    required int statementBalanceCents,
    required String statementDate,
    required bool adjust,
    AssetSplit? assetSplit,
  }) {
    final account = _store.accounts.getById(accountId);
    if (account == null || account.deleted) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: AccountStrings.notFound,
        detail: 'Reconcile rejected: account $accountId not found or deleted',
      );
    }
    if (account.archived) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AccountStrings.archived,
        detail: 'Reconcile rejected: account $accountId archived',
      );
    }
    if (assetSplit != null && account.onBudget) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AssetStrings.investmentsOnly,
        detail: 'Reconcile by class rejected: account $accountId is on budget',
      );
    }
    final dateMs = DayDate.parseToMs(statementDate);
    if (dateMs == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: DateStrings.invalidDate(statementDate),
        detail: 'Reconcile rejected: bad date "$statementDate"',
      );
    }

    final balanceCents = account.initialBalanceCents + _store.transactions.sumThrough(account.id, dateMs);
    final differenceCents = statementBalanceCents - balanceCents;
    if (differenceCents != 0 && !adjust) {
      _log.info('Reconcile ${account.id}: difference $differenceCents, nothing locked');
      return OpResult.okData(
        ReconciliationResult(
          statementBalanceCents: statementBalanceCents,
          accountBalanceCents: balanceCents,
          isReconciled: false,
          lockedCount: 0,
        ),
      );
    }

    final unlocked = _store.transactions.query(
      'deleted = 0 AND is_reconciled = 0 AND account_id = ? AND date_occurred <= ?',
      [account.id, dateMs],
    );
    return runWrite(
      _log,
      'Reconcile ${account.id}',
      () => _store.database.transaction(() {
        for (final transaction in unlocked) {
          _store.transactions.save(transaction.copyWith(isReconciled: true));
        }
        if (differenceCents != 0) {
          _store.transactions.save(_adjustment(account, differenceCents, dateMs));
        }
        final through = max(account.reconciledThrough ?? dateMs, dateMs);
        _store.accounts.save(
          account.copyWith(reconciledThrough: through, assetSplit: through == dateMs ? assetSplit : null),
        );
        return ReconciliationResult(
          statementBalanceCents: statementBalanceCents,
          accountBalanceCents: balanceCents,
          isReconciled: true,
          lockedCount: unlocked.length,
        );
      }),
    );
  }

  Transaction _adjustment(Account account, int amountCents, int dateMs) {
    final month = BudgetMonth.forDate(dateMs, closingDay: account.closingDay);
    return Transaction(
      id: newId(),
      accountId: account.id,
      categoryId: account.onBudget ? Category.systemEnvelopeId : null,
      payee: ReconciliationStrings.adjustmentPayee,
      amountCents: amountCents,
      dateOccurred: dateMs,
      budgetMonth: month.month,
      budgetYear: month.year,
      isSystem: true,
      isReconciled: true,
    );
  }
}
