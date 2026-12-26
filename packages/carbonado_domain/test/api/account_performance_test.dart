import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/account_performance.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Account performance test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late ReconciliationService reconciliation;
  late String checking;
  late String stocks;

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log);
    reconciliation = ReconciliationService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2025-01-01', initialBalanceCents: 5000000).data!.id;
    stocks = accounts
        .create(name: 'Stocks', startDate: '2025-10-15', initialBalanceCents: 1000000, onBudget: false)
        .data!
        .id;
  });

  tearDown(() => store.close());

  AccountPerformance performance() => accounts.performance(stocks).data!;

  List<int> month(String text) {
    final row = performance().months.singleWhere((row) => row.month == BudgetMonth.tryParse(text));
    return [row.transfersCents, row.gainCents, row.putInCents, row.valueCents];
  }

  void transfer(String from, String to, int amountCents, String date) => expect(
    transactions.createTransfer(fromAccountId: from, toAccountId: to, amountCents: amountCents, date: date).ok,
    isTrue,
  );

  void reconcile(int balanceCents, String date) => expect(
    reconciliation
        .reconcile(accountId: stocks, statementBalanceCents: balanceCents, statementDate: date, adjust: true)
        .ok,
    isTrue,
  );

  test('a transfer in is money put in and the adjustment is the gain', () {
    transfer(checking, stocks, 30000, '2025-12-05');
    reconcile(1045000, '2025-12-31');

    expect(month('2025-11'), [0, 0, 1000000, 1000000]);
    expect(month('2025-12'), [30000, 15000, 1030000, 1045000]);
    expect([performance().valueCents, performance().putInCents, performance().gainCents], [1045000, 1030000, 15000]);
    expect(performance().gainRate, closeTo(0.01456, 0.00001));
  });

  test('a transfer out reduces the money put in and keeps the gain', () {
    reconcile(1050000, '2025-10-31');
    transfer(stocks, checking, 200000, '2025-11-10');

    expect(month('2025-10'), [0, 50000, 1000000, 1050000]);
    expect(month('2025-11'), [-200000, 0, 800000, 850000]);
    expect(performance().gainCents, 50000);
  });

  test('a loss is a negative gain', () {
    reconcile(900000, '2025-11-30');

    expect(month('2025-11'), [0, -100000, 1000000, 900000]);
    expect(performance().gainRate, -0.1);
  });

  test('dividends and fees count as gain', () {
    transactions
      ..create(accountId: stocks, amountCents: 5000, date: '2025-11-03')
      ..create(accountId: stocks, amountCents: -1200, date: '2025-11-20');

    expect(month('2025-11'), [0, 3800, 1000000, 1003800]);
  });

  test('a month without a reconciliation moves its gain to the next one', () {
    reconcile(1010000, '2025-10-31');
    reconcile(1040000, '2025-12-31');

    expect(month('2025-10'), [0, 10000, 1000000, 1010000]);
    expect(month('2025-11'), [0, 0, 1000000, 1010000]);
    expect(month('2025-12'), [0, 30000, 1000000, 1040000]);
  });

  test('the months follow the date and not the budget month', () {
    transactions.create(accountId: stocks, amountCents: 100, date: '2025-11-30', budgetMonth: '2025-12');

    expect(month('2025-11'), [0, 100, 1000000, 1000100]);
    expect(month('2025-12'), [0, 0, 1000000, 1000100]);
  });

  test('the months go from the start date to the current month and end at the balance', () {
    final now = DateTime.now();
    final current = BudgetMonth(year: now.year, month: now.month);
    transactions.create(accountId: stocks, amountCents: 700, date: '2025-08-01');

    final months = performance().months;
    expect(months.first.month, const BudgetMonth(year: 2025, month: 10));
    expect(months.last.month, current);
    expect(months, hasLength(current.sortKey - months.first.month.sortKey + 1));
    expect(month('2025-10'), [0, 700, 1000000, 1000700]);
  });

  test('a transaction after the current month extends the months up to it', () {
    final now = DateTime.now();
    final later = BudgetMonth(year: now.year, month: now.month).next().next();
    transactions.create(accountId: stocks, amountCents: 700, date: '$later-01');

    expect(performance().months.last.month, later);
    expect(performance().valueCents, accounts.balanceCents(store.accounts.getById(stocks)!));
  });

  test('deleted transactions do not count', () {
    final dividend = transactions.create(accountId: stocks, amountCents: 5000, date: '2025-11-03').data!;
    transactions.delete(dividend.id);

    expect(performance().gainCents, 0);
  });

  test('there is no percent when the money put in is zero or negative', () {
    transfer(stocks, checking, 1000000, '2025-11-10');
    expect(performance().gainRate, isNull);

    transfer(stocks, checking, 100, '2025-11-11');
    expect(performance().putInCents, -100);
    expect(performance().gainRate, isNull);
  });

  test('the gains of a year add all investments per month', () {
    final crypto = accounts
        .create(name: 'Crypto', startDate: '2025-12-01', initialBalanceCents: 100000, onBudget: false)
        .data!
        .id;
    transfer(checking, stocks, 30000, '2025-12-05');
    transactions
      ..create(accountId: checking, amountCents: 9900, date: '2025-12-10')
      ..create(accountId: stocks, amountCents: 700, date: '2025-11-30', budgetMonth: '2025-12')
      ..create(accountId: stocks, amountCents: 5000, date: '2025-12-31')
      ..create(accountId: stocks, amountCents: 1100, date: '2026-01-01')
      ..create(accountId: crypto, amountCents: -8000, date: '2025-12-20');

    final gains = accounts.investmentGains('2025').data!;
    expect(gains.accounts.map((account) => account.accountName), unorderedEquals(['Stocks', 'Crypto']));
    expect([gains.centsAt(1), gains.centsAt(11), gains.centsAt(12)], [0, 700, -3000]);
    expect(gains.accounts.singleWhere((account) => account.accountName == 'Stocks').totalCents, 5700);
    expect(gains.totalCents, -2300);
    expect(accounts.investmentGains('2026').data!.totalCents, 1100);
  });

  test('the gains of a year are empty without investments and reject an invalid year', () {
    accounts.delete(stocks);

    expect(accounts.investmentGains('2025').data!.accounts, isEmpty);
    expect(accounts.investmentGains('25').code, OpErrorCode.invalidValue);
  });

  test('rejects a current account and an unknown account', () {
    expect(accounts.performance(checking).code, OpErrorCode.notAllowed);
    expect(accounts.performance('missing').code, OpErrorCode.notFound);
  });
}
