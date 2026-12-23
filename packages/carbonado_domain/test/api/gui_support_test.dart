import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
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

  test('history names holdings and their monthly amounts', () {
    store.investments.save(
      Investment(id: 'inv_1', accountId: savings, name: 'ETF DCAM', assetClass: AssetClass.realEstate),
    );
    store.investmentAmounts.save(
      const InvestmentAmount(id: 'inv_1:2026-11', investmentId: 'inv_1', month: 11, year: 2026, amountCents: 601012),
    );

    final added = history.list(table: Tables.investments).data!.single;
    final amount = history.list(table: Tables.investmentAmounts).data!.single;

    expect(amount.item, HistoryStrings.investmentAmount('ETF DCAM', '2026-11'));
    expect(added.item, HistoryStrings.investment('ETF DCAM'));
    expect(added.text, contains(HistoryStrings.assetClasses['realEstate']));
  });

  test('history shows the account type and the opening date as readable text', () {
    store.accounts.save(
      store.accounts
          .getById(savings)!
          .copyWith(
            accountType: AccountType.peaPme,
            openingDate: DateTime.utc(2022, 3, 15).millisecondsSinceEpoch,
          ),
    );

    final line = history.list(table: Tables.accounts).data!.first;

    expect(line.text, contains(HistoryStrings.accountTypes['peaPme']));
    expect(line.text, contains('2022-03-15'));
    expect(line.text, isNot(contains('peaPme')));
  });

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
