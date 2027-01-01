import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Reconciliation service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  const statementDate = '2026-11-30';
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late ReconciliationService service;
  late String checking;
  late String card;
  late String savings;
  late String groceries;
  late String saving;

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log);
    service = ReconciliationService(store, log);
    final categories = CategoryService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 100000).data!.id;
    card = accounts.create(name: 'Card', startDate: '2026-10-01', closingDay: 23).data!.id;
    savings = accounts.create(name: 'Savings', startDate: '2026-10-01', onBudget: false).data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense').data!.id;
    saving = categories.create(name: 'Saving', type: 'saving').data!.id;
  });

  tearDown(() => store.close());

  Transaction spend(String accountId, int cents, String date) =>
      transactions.create(accountId: accountId, amountCents: -cents, date: date, categoryId: groceries).data!;

  Transaction current(Transaction transaction) => store.transactions.getById(transaction.id)!;

  Transaction adjustmentOf(String accountId) =>
      transactions.listByAccount(accountId).singleWhere((transaction) => transaction.isSystem);

  group('reconcile', () {
    test('rejects an archived account', () {
      accounts.archive(card);

      final result = service.reconcile(
        accountId: card,
        statementBalanceCents: 100,
        statementDate: statementDate,
        adjust: true,
      );

      expect(result.code, OpErrorCode.notAllowed);
      expect(transactions.listByAccount(card), isEmpty);
    });

    test('a matching balance locks transactions up to the statement date', () {
      final older = spend(checking, 1000, '2026-10-15');
      final onDate = spend(checking, 2000, statementDate);
      final later = spend(checking, 4000, '2026-12-01');

      final result = service
          .reconcile(accountId: checking, statementBalanceCents: 97000, statementDate: statementDate)
          .data!;

      expect(result.isReconciled, isTrue);
      expect(result.lockedCount, 2);
      expect(result.adjustmentCents, 0);
      expect(current(older).isReconciled, isTrue);
      expect(current(onDate).isReconciled, isTrue);
      expect(current(later).isReconciled, isFalse);
      expect(store.accounts.getById(checking)!.reconciledThrough, DayDate.parseToMs(statementDate));
    });

    test('uses the transaction date, not the budget month', () {
      final nextBudgetMonth = spend(card, 1000, '2026-11-24');

      final result = service
          .reconcile(accountId: card, statementBalanceCents: -1000, statementDate: statementDate)
          .data!;

      expect(result.isReconciled, isTrue);
      expect(current(nextBudgetMonth).isReconciled, isTrue);
    });

    test('ignores deleted transactions', () {
      final deleted = spend(checking, 1000, '2026-11-05');
      transactions.delete(deleted.id);

      final result = service
          .reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: statementDate)
          .data!;

      expect(result.isReconciled, isTrue);
      expect(result.lockedCount, 0);
    });

    test('a mismatch reports the difference and changes nothing', () {
      final transaction = spend(checking, 1000, '2026-11-05');

      final result = service
          .reconcile(accountId: checking, statementBalanceCents: 98000, statementDate: statementDate)
          .data!;

      expect(result.isReconciled, isFalse);
      expect(result.accountBalanceCents, 99000);
      expect(result.differenceCents, -1000);
      expect(result.lockedCount, 0);
      expect(current(transaction).isReconciled, isFalse);
      expect(transactions.listByAccount(checking), hasLength(1));
      expect(store.accounts.getById(checking)!.reconciledThrough, isNull);
    });

    test('adjust adds a locked System Envelope transaction on budget', () {
      final transaction = spend(checking, 1000, '2026-11-05');

      final result = service
          .reconcile(accountId: checking, statementBalanceCents: 98000, statementDate: statementDate, adjust: true)
          .data!;

      final adjustment = adjustmentOf(checking);
      expect(result.isReconciled, isTrue);
      expect(result.lockedCount, 1);
      expect(result.adjustmentCents, -1000);
      expect(current(transaction).isReconciled, isTrue);
      expect(adjustment.amountCents, -1000);
      expect(adjustment.categoryId, Category.systemEnvelopeId);
      expect(adjustment.payee, ReconciliationStrings.adjustmentPayee);
      expect(adjustment.dateOccurred, DayDate.parseToMs(statementDate));
      expect(adjustment.isReconciled, isTrue);
      expect(BudgetService(store, log).month('2026-11').data!.adjustmentsCents, -1000);
    });

    test('adjust has no category off budget', () {
      service.reconcile(accountId: savings, statementBalanceCents: 5000, statementDate: statementDate, adjust: true);

      final adjustment = adjustmentOf(savings);
      expect(adjustment.amountCents, 5000);
      expect(adjustment.categoryId, isNull);
    });

    test('adjust uses the closing day for the budget month', () {
      service.reconcile(accountId: card, statementBalanceCents: -500, statementDate: statementDate, adjust: true);

      final adjustment = adjustmentOf(card);
      expect([adjustment.budgetYear, adjustment.budgetMonth], [2026, 12]);
    });

    test('adjust adds nothing when the balances match', () {
      service.reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: statementDate, adjust: true);

      expect(transactions.listByAccount(checking), isEmpty);
    });

    test('an earlier statement keeps the latest reconciled date', () {
      service
        ..reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: statementDate)
        ..reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: '2026-10-31');

      expect(store.accounts.getById(checking)!.reconciledThrough, DayDate.parseToMs(statementDate));
    });

    test('changing the closing day keeps the reconciled date', () {
      service.reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: statementDate);

      accounts.setClosingDay(checking, 20);

      expect(store.accounts.getById(checking)!.reconciledThrough, DayDate.parseToMs(statementDate));
    });

    test('marks only the reconciled side of a transfer, and both sides are locked', () {
      final pair = transactions
          .createTransfer(
            fromAccountId: checking,
            toAccountId: savings,
            amountCents: 1000,
            date: '2026-11-05',
            categoryId: saving,
          )
          .data!;

      service.reconcile(accountId: checking, statementBalanceCents: 99000, statementDate: statementDate);

      expect(current(pair.first).isReconciled, isTrue);
      expect(current(pair.last).isReconciled, isFalse);
      expect(transactions.delete(pair.last.id).code, OpErrorCode.notAllowed);
    });

    test('rejects an unknown account and a bad date', () {
      expect(
        service.reconcile(accountId: 'missing', statementBalanceCents: 0, statementDate: statementDate).code,
        OpErrorCode.notFound,
      );
      expect(
        service.reconcile(accountId: checking, statementBalanceCents: 0, statementDate: '2026-13-40').code,
        OpErrorCode.invalidValue,
      );
    });
  });

  group('unlock', () {
    test('allows the amount to change again', () {
      final transaction = spend(checking, 1000, '2026-11-05');
      service.reconcile(accountId: checking, statementBalanceCents: 99000, statementDate: statementDate);
      expect(transactions.update(transaction.id, amountCents: -2000).code, OpErrorCode.notAllowed);

      expect(service.unlock(transaction.id).data!.isReconciled, isFalse);

      expect(transactions.update(transaction.id, amountCents: -2000).ok, isTrue);
    });

    test('clears both sides of a transfer', () {
      final pair = transactions
          .createTransfer(
            fromAccountId: checking,
            toAccountId: savings,
            amountCents: 1000,
            date: '2026-11-05',
            categoryId: saving,
          )
          .data!;
      service
        ..reconcile(accountId: checking, statementBalanceCents: 99000, statementDate: statementDate)
        ..reconcile(accountId: savings, statementBalanceCents: 1000, statementDate: statementDate)
        ..unlock(pair.first.id);

      expect(current(pair.first).isReconciled, isFalse);
      expect(current(pair.last).isReconciled, isFalse);
    });

    test('rejects an unknown transaction', () {
      expect(service.unlock('missing').code, OpErrorCode.notFound);
    });
  });

  group('backdated warning', () {
    final expected = TransactionStrings.backdated('Checking', statementDate);

    setUp(() {
      service.reconcile(accountId: checking, statementBalanceCents: 100000, statementDate: statementDate);
    });

    OpResult<Transaction> create(String date) =>
        transactions.create(accountId: checking, amountCents: -100, date: date, categoryId: groceries);

    test('a new transaction before the statement date warns and is saved', () {
      final result = create('2026-11-15');

      expect(result.ok, isTrue);
      expect(result.warning, expected);
      expect(transactions.listByAccount(checking), hasLength(1));
    });

    test('a new transaction on the statement date warns', () {
      expect(create(statementDate).warning, expected);
    });

    test('a new transaction after the statement date does not warn', () {
      expect(create('2026-12-01').warning, isNull);
    });

    test('an account never reconciled does not warn', () {
      final result = transactions.create(
        accountId: card,
        amountCents: -100,
        date: '2026-11-15',
        categoryId: groceries,
      );

      expect(result.warning, isNull);
    });

    test('a transfer warns for either account', () {
      final result = transactions.createTransfer(
        fromAccountId: savings,
        toAccountId: checking,
        amountCents: 100,
        date: '2026-11-15',
        categoryId: saving,
      );

      expect(result.warning, expected);
    });

    test('moving a transaction into the reconciled period warns', () {
      final transaction = create('2026-12-01').data!;

      expect(transactions.update(transaction.id, date: '2026-11-15').warning, expected);
    });

    test('moving one side of a transfer does not warn for the other account', () {
      final pair = transactions
          .createTransfer(
            fromAccountId: savings,
            toAccountId: checking,
            amountCents: 100,
            date: '2026-12-01',
            categoryId: saving,
          )
          .data!;

      expect(transactions.update(pair.first.id, date: statementDate).warning, isNull);
    });

    test('an edit that keeps the date does not warn', () {
      final transaction = create('2026-11-15').data!;

      expect(transactions.update(transaction.id, payee: 'Market').warning, isNull);
      expect(transactions.update(transaction.id, date: '2026-11-15').warning, isNull);
    });

    test('moving a transaction after the statement date does not warn', () {
      final transaction = create('2026-12-01').data!;

      expect(transactions.update(transaction.id, date: '2026-12-02').warning, isNull);
    });
  });
}
