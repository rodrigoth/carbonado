import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/dto/year_overview.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Budget service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late BudgetService budget;
  late TransactionService transactions;
  late String checking;
  late String savings;
  late String salary;
  late String rent;
  late String groceries;
  late String saving;

  setUp(() {
    store = LocalStore.inMemory();
    budget = BudgetService(store, log);
    transactions = TransactionService(store, log);
    final accounts = AccountService(store, log);
    final categories = CategoryService(store, log);
    final plans = PlanService(store, log);

    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 100000).data!.id;
    savings = accounts
        .create(name: 'Savings', startDate: '2026-10-01', initialBalanceCents: 500000, onBudget: false)
        .data!
        .id;
    salary = categories.create(name: 'Salary', type: 'income').data!.id;
    rent = categories.create(name: 'Rent', type: 'expense').data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense').data!.id;
    saving = categories.create(name: 'Emergency fund', type: 'saving').data!.id;

    plans
      ..setPlanned(categoryId: salary, month: '2026-10', amountCents: 300000)
      ..setPlanned(categoryId: rent, month: '2026-10', amountCents: 90000)
      ..setPlanned(categoryId: groceries, month: '2026-10', amountCents: 25000);

    transactions
      ..create(accountId: checking, amountCents: 300000, date: '2026-10-01', categoryId: salary)
      ..create(accountId: checking, amountCents: -90000, date: '2026-10-03', categoryId: rent)
      ..create(accountId: checking, amountCents: -12000, date: '2026-10-10', categoryId: groceries)
      ..create(accountId: checking, amountCents: -8000, date: '2026-10-20', categoryId: groceries)
      ..createTransfer(
        fromAccountId: checking,
        toAccountId: savings,
        amountCents: 30000,
        date: '2026-10-25',
        categoryId: saving,
      )
      ..create(accountId: savings, amountCents: 500, date: '2026-10-31');
  });

  tearDown(() => store.close());

  CategoryLine line(MonthSummary summary, String categoryId) =>
      summary.lines.singleWhere((line) => line.categoryId == categoryId);

  YearCategoryLine yearLine(YearOverview overview, String categoryId) =>
      overview.lines.singleWhere((line) => line.categoryId == categoryId);

  void archive(String categoryId) =>
      store.categories.save(store.categories.getById(categoryId)!.copyWith(archived: true));

  void hideSavings() => AccountService(store, log).update(savings, showInBudget: false);

  void transferToSavings({required int amountCents, required int month}) {
    const year = 2026;
    const day = 15;
    final date = DateTime.utc(year, month, day).millisecondsSinceEpoch;
    store.transactions
      ..save(
        Transaction(
          id: 'out_$month',
          accountId: checking,
          transferAccountId: savings,
          transferTransactionId: 'in_$month',
          amountCents: -amountCents,
          dateOccurred: date,
          budgetMonth: month,
          budgetYear: year,
        ),
      )
      ..save(
        Transaction(
          id: 'in_$month',
          accountId: savings,
          transferAccountId: checking,
          transferTransactionId: 'out_$month',
          amountCents: amountCents,
          dateOccurred: date,
          budgetMonth: month,
          budgetYear: year,
        ),
      );
  }

  group('month', () {
    test('shows planned, real, and remaining per category', () {
      final october = budget.month('2026-10').data!;

      expect(line(october, groceries).plannedCents, 25000);
      expect(line(october, groceries).realCents, 20000);
      expect(line(october, groceries).remainingCents, 5000);
      expect(line(october, salary).realCents, 300000);
      expect(line(october, saving).plannedCents, 0);
      expect(line(october, saving).realCents, 30000);
    });

    test('income remaining is positive above the plan and negative below it', () {
      transactions
        ..create(accountId: checking, amountCents: 20000, date: '2026-10-05', categoryId: salary)
        ..create(accountId: checking, amountCents: 280000, date: '2026-11-01', categoryId: salary);
      PlanService(store, log).setPlanned(categoryId: salary, month: '2026-11', amountCents: 300000);

      final october = budget.month('2026-10').data!;
      final november = budget.month('2026-11').data!;
      final overview = budget.year('2026').data!;

      expect(line(october, salary).remainingCents, 20000);
      expect(october.income.remainingCents, 20000);
      expect(line(november, salary).remainingCents, -20000);
      expect(november.income.remainingCents, -20000);
      expect(yearLine(overview, salary).remainingCents, 0);
      expect(overview.monthTotals(CategoryType.income, 10).remainingCents, 20000);
      expect(overview.monthTotals(CategoryType.income, 11).remainingCents, -20000);
    });

    test('totals per type and leftover use only on-budget money', () {
      final october = budget.month('2026-10').data!;

      expect(october.carryInCents, 100000);
      expect(october.income.realCents, 300000);
      expect(october.expense.plannedCents, 115000);
      expect(october.expense.realCents, 110000);
      expect(october.saving.realCents, 30000);
      expect(october.leftoverCents, 260000);
    });

    test('debt payments count against the leftover', () {
      final loan = CategoryService(store, log).create(name: 'Car loan', type: 'debt').data!.id;
      transactions.create(accountId: checking, amountCents: -15000, date: '2026-11-15', categoryId: loan);

      final november = budget.month('2026-11').data!;

      expect(line(november, loan).realCents, 15000);
      expect(november.debt.realCents, 15000);
      expect(november.leftoverCents, 245000);
    });

    test('leftover carries into the next month', () {
      final november = budget.month('2026-11').data!;

      expect(november.carryInCents, 260000);
      expect(november.leftoverCents, 260000);
      expect(line(november, groceries).plannedCents, 0);
    });

    test('planned leftover uses the real carry in and the planned amounts of every type', () {
      final loan = CategoryService(store, log).create(name: 'Car loan', type: 'debt').data!.id;
      PlanService(store, log)
        ..setPlanned(categoryId: salary, month: '2026-11', amountCents: 300000)
        ..setPlanned(categoryId: loan, month: '2026-11', amountCents: 40000)
        ..setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000)
        ..setPlanned(categoryId: saving, month: '2026-11', amountCents: 20000)
        ..setPlanned(categoryId: savings, month: '2026-11', amountCents: 10000);
      transactions.create(accountId: checking, amountCents: -5000, date: '2026-11-02', categoryId: groceries);

      final november = budget.month('2026-11').data!;

      expect(november.carryInCents, 260000);
      expect(november.plannedLeftoverCents, 400000);
      expect(november.leftoverCents, 255000);
      expect(budget.month('2026-12').data!.carryInCents, 255000);
    });

    test('planned leftover counts initial balances and adjustments, and can be negative', () {
      transactions.create(
        accountId: checking,
        amountCents: -900,
        date: '2026-10-31',
        categoryId: Category.systemEnvelopeId,
      );
      PlanService(store, log).setPlanned(categoryId: rent, month: '2026-10', amountCents: 400000);

      expect(budget.month('2026-10').data!.plannedLeftoverCents, -25900);
    });

    test('budget month decides where a transaction counts', () {
      transactions.create(
        accountId: checking,
        amountCents: 310000,
        date: '2026-10-28',
        categoryId: salary,
        budgetMonth: '2026-11',
      );

      expect(budget.month('2026-10').data!.income.realCents, 300000);
      expect(budget.month('2026-11').data!.income.realCents, 310000);
      expect(budget.month('2026-11').data!.carryInCents, 260000);
    });

    test('new on-budget account adds its initial balance to the carry in of its start month', () {
      AccountService(store, log).create(name: 'Card', startDate: '2026-11-05', initialBalanceCents: -20000);

      expect(budget.month('2026-10').data!.leftoverCents, 260000);
      expect(budget.month('2026-11').data!.carryInCents, 240000);
      expect(budget.month('2026-11').data!.leftoverCents, 240000);
      expect(budget.month('2026-12').data!.carryInCents, 240000);
    });

    test('System Envelope transactions count as adjustments, not as a line', () {
      transactions.create(
        accountId: checking,
        amountCents: -900,
        date: '2026-11-30',
        categoryId: Category.systemEnvelopeId,
      );
      final november = budget.month('2026-11').data!;

      expect(november.adjustmentsCents, -900);
      expect(november.leftoverCents, 259100);
      expect(november.lines.map((line) => line.categoryId), isNot(contains(Category.systemEnvelopeId)));
    });

    test('deleted transactions do not count', () {
      final extra = transactions
          .create(accountId: checking, amountCents: -5000, date: '2026-10-15', categoryId: groceries)
          .data!;
      transactions.delete(extra.id);

      expect(line(budget.month('2026-10').data!, groceries).realCents, 20000);
    });

    test('lines are ordered by type then name, off-budget accounts last', () {
      final names = budget.month('2026-10').data!.lines.map((line) => line.name);
      expect(names, ['Salary', 'Groceries', 'Rent', 'Emergency fund', 'Savings']);
    });

    test('an uncategorised transfer to an off-budget account counts on its line', () {
      transferToSavings(amountCents: 20000, month: 11);

      final november = budget.month('2026-11').data!;
      final savingsLine = line(november, savings);

      expect(savingsLine.isAccount, isTrue);
      expect(savingsLine.type, CategoryType.saving);
      expect(savingsLine.realCents, 20000);
      expect(november.saving.realCents, 20000);
    });

    test('the carry-over includes uncategorised transfers to off-budget accounts', () {
      transferToSavings(amountCents: 20000, month: 10);

      expect(budget.month('2026-10').data!.leftoverCents, 240000);
      expect(budget.month('2026-11').data!.carryInCents, 240000);
    });

    test('a hidden off-budget account has no line and cannot be planned', () {
      hideSavings();

      final ids = budget.month('2026-11').data!.lines.map((line) => line.categoryId);

      expect(ids, isNot(contains(savings)));
      expect(
        PlanService(store, log).setPlanned(categoryId: savings, month: '2026-11', amountCents: 1).code,
        OpErrorCode.notFound,
      );
    });

    test('a hidden off-budget account shows its uncategorised transfers with its stored plan', () {
      PlanService(store, log).setPlanned(categoryId: savings, month: '2026-10', amountCents: 25000);
      hideSavings();
      transferToSavings(amountCents: 20000, month: 10);

      final october = budget.month('2026-10').data!;
      final savingsLine = line(october, savings);

      expect(savingsLine.plannedCents, 25000);
      expect(savingsLine.realCents, 20000);
      expect(october.leftoverCents, 240000);
      expect(budget.month('2026-11').data!.carryInCents, october.leftoverCents);
    });

    test('rejects a bad month', () {
      expect(budget.month('October').code, OpErrorCode.invalidValue);
    });
  });

  group('year', () {
    test('shows the plan and the transfers of an off-budget account', () {
      PlanService(store, log).setPlanned(categoryId: savings, month: '2026-11', amountCents: 25000);
      transferToSavings(amountCents: 20000, month: 11);

      final savingsLine = yearLine(budget.year('2026').data!, savings);

      expect(savingsLine.isAccount, isTrue);
      expect(savingsLine.monthAmount(11).plannedCents, 25000);
      expect(savingsLine.monthAmount(11).realCents, 20000);
      expect(line(budget.month('2026-11').data!, savings).plannedCents, 25000);
    });

    test('shows planned and real per category and month', () {
      final overview = budget.year('2026').data!;
      final groceriesLine = yearLine(overview, groceries);

      expect(overview.year, 2026);
      expect(groceriesLine.months, hasLength(12));
      expect(groceriesLine.monthAmount(10).plannedCents, 25000);
      expect(groceriesLine.monthAmount(10).realCents, 20000);
      expect(groceriesLine.monthAmount(11).realCents, 0);
      expect(yearLine(overview, salary).monthAmount(10).realCents, 300000);
      expect(yearLine(overview, saving).monthAmount(10).realCents, 30000);
    });

    test('sums the months of each line', () {
      PlanService(store, log).setPlanned(categoryId: groceries, month: '2026-11', amountCents: 30000);
      transactions.create(accountId: checking, amountCents: -5000, date: '2026-11-02', categoryId: groceries);

      final groceriesLine = yearLine(budget.year('2026').data!, groceries);

      expect(groceriesLine.plannedCents, 55000);
      expect(groceriesLine.realCents, 25000);
      expect(groceriesLine.remainingCents, 30000);
    });

    test('totals per type for the year and for one month', () {
      transactions.create(accountId: checking, amountCents: -4000, date: '2026-11-02', categoryId: rent);
      final overview = budget.year('2026').data!;

      expect(overview.totals(CategoryType.expense).plannedCents, 115000);
      expect(overview.totals(CategoryType.expense).realCents, 114000);
      expect(overview.monthTotals(CategoryType.expense, 10).realCents, 110000);
      expect(overview.monthTotals(CategoryType.expense, 11).realCents, 4000);
      expect(overview.totals(CategoryType.income).realCents, 300000);
    });

    test('budget month decides the year where a transaction counts', () {
      transactions.create(
        accountId: checking,
        amountCents: 310000,
        date: '2026-12-28',
        categoryId: salary,
        budgetMonth: '2027-01',
      );

      expect(budget.year('2026').data!.totals(CategoryType.income).realCents, 300000);
      expect(yearLine(budget.year('2027').data!, salary).monthAmount(1).realCents, 310000);
    });

    test('lines hide the System Envelope', () {
      transactions.create(
        accountId: checking,
        amountCents: -900,
        date: '2026-11-30',
        categoryId: Category.systemEnvelopeId,
      );

      final ids = budget.year('2026').data!.lines.map((line) => line.categoryId);

      expect(ids, isNot(contains(Category.systemEnvelopeId)));
    });

    test('rejects a bad year', () {
      expect(budget.year('26').code, OpErrorCode.invalidValue);
    });
  });

  group('years', () {
    test('lists years with plans or transactions, newest first', () {
      PlanService(store, log).setPlanned(categoryId: rent, month: '2030-01', amountCents: 90000);
      transactions.create(accountId: checking, amountCents: -1000, date: '2020-05-01', categoryId: groceries);

      final years = budget.years();

      expect(years, containsAllInOrder([2030, 2026, 2020]));
      expect(years, [...years]..sort((a, b) => b.compareTo(a)));
    });

    test('always includes the current year', () {
      expect(budget.years(), contains(DateTime.now().year));
    });
  });

  group('archived categories', () {
    test('show only in the months with a planned or real amount', () {
      final before = budget.month('2026-10').data!;
      archive(groceries);
      archive(saving);

      final october = budget.month('2026-10').data!;
      expect(line(october, groceries).realCents, 20000);
      expect(line(october, saving).realCents, 30000);
      expect(october.leftoverCents, before.leftoverCents);
      expect(october.plannedLeftoverCents, before.plannedLeftoverCents);

      final november = budget.month('2026-11').data!;
      expect(november.lines.map((line) => line.categoryId), isNot(contains(groceries)));
      expect(november.lines.map((line) => line.categoryId), contains(rent));
      expect(november.carryInCents, before.leftoverCents);
    });

    test('show with only a planned amount, but not with a zero plan', () {
      final plans = PlanService(store, log)
        ..setPlanned(categoryId: groceries, month: '2026-11', amountCents: 100)
        ..setPlanned(categoryId: groceries, month: '2026-12', amountCents: 0);
      archive(groceries);

      expect(plans.listYear(2026), hasLength(5));
      expect(line(budget.month('2026-11').data!, groceries).plannedCents, 100);
      expect(
        budget.month('2026-12').data!.lines.map((line) => line.categoryId),
        isNot(contains(groceries)),
      );
    });

    test('show only in the years with a planned or real amount', () {
      archive(groceries);

      expect(yearLine(budget.year('2026').data!, groceries).realCents, 20000);
      expect(budget.year('2027').data!.lines.map((line) => line.categoryId), isNot(contains(groceries)));
      expect(budget.year('2027').data!.lines.map((line) => line.categoryId), contains(rent));
    });
  });

  test('an archived investment shows only in the months and years with a planned or real amount', () {
    PlanService(store, log).setPlanned(categoryId: savings, month: '2026-12', amountCents: 100);
    transactions.createTransfer(fromAccountId: checking, toAccountId: savings, amountCents: 700, date: '2026-10-26');
    final before = budget.month('2026-10').data!;
    store.accounts.save(store.accounts.getById(savings)!.copyWith(archived: true));
    Iterable<String> idsOf(String month) => budget.month(month).data!.lines.map((line) => line.categoryId);

    expect(line(budget.month('2026-10').data!, savings).realCents, 700);
    expect(budget.month('2026-10').data!.leftoverCents, before.leftoverCents);
    expect(idsOf('2026-11'), isNot(contains(savings)));
    expect(line(budget.month('2026-12').data!, savings).plannedCents, 100);
    expect(yearLine(budget.year('2026').data!, savings).plannedCents, 100);
    expect(budget.year('2027').data!.lines.map((line) => line.categoryId), isNot(contains(savings)));
  });
}
