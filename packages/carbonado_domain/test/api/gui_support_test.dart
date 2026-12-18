import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Domain helpers used by the GUI
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late HistoryService history;
  late String checking;
  late String savings;
  late String groceries;
  late String saving;

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log);
    history = HistoryService(store, log);
    final categories = CategoryService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 100000).data!.id;
    savings = accounts.create(name: 'Savings', startDate: '2026-10-01', onBudget: false).data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense').data!.id;
    saving = categories.create(name: 'Saving', type: 'saving').data!.id;
  });

  tearDown(() => store.close());

  test('previous month crosses the year', () {
    expect(const BudgetMonth(year: 2026, month: 11).previous(), const BudgetMonth(year: 2026, month: 10));
    expect(const BudgetMonth(year: 2026, month: 1).previous(), const BudgetMonth(year: 2025, month: 12));
  });

  test('balance is the initial balance plus active transactions', () {
    transactions.create(accountId: checking, amountCents: -1000, date: '2026-11-05', categoryId: groceries);
    final deleted = transactions
        .create(accountId: checking, amountCents: -500, date: '2026-11-06', categoryId: groceries)
        .data!;
    transactions.delete(deleted.id);

    expect(accounts.balanceCents(store.accounts.getById(checking)!), 99000);
  });

  test('a transfer is locked when the other side is reconciled', () {
    final pair = transactions
        .createTransfer(
          fromAccountId: checking,
          toAccountId: savings,
          amountCents: 1000,
          date: '2026-11-05',
          categoryId: saving,
        )
        .data!;
    expect(transactions.isLocked(pair.last), isFalse);

    ReconciliationService(
      store,
      log,
    ).reconcile(accountId: checking, statementBalanceCents: 99000, statementDate: '2026-11-30');

    expect(transactions.isLocked(pair.last), isTrue);
  });

  test('a full id selects its item even when a plan id starts with it', () {
    PlanService(store, log).setPlanned(categoryId: groceries, month: '2026-11', amountCents: 100);

    final entries = history.item(groceries).data!;

    expect(entries.every((entry) => entry.rowId == groceries), isTrue);
  });

  test('history lines group a new item and format an edit', () {
    final transaction = transactions
        .create(accountId: checking, amountCents: -1000, date: '2026-11-05', categoryId: groceries, payee: 'Market')
        .data!;
    transactions.update(transaction.id, amountCents: -2000);

    final lines = history.item(transaction.id).data!;

    expect(lines, hasLength(2));
    expect(lines.first.item, 'transaction "Market" of 2026-11-05');
    expect(lines.first.text, allOf(startsWith('Added'), contains('account: Checking'), contains('category: Groceries')));
    expect(lines.last.text, 'Changed transaction "Market" of 2026-11-05: amount: -10,00\u00A0€ → -20,00\u00A0€');
  });
}
