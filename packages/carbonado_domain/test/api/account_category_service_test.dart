import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Account and category service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late CategoryService categories;
  late TransactionService transactions;

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    categories = CategoryService(store, log);
    transactions = TransactionService(store, log);
  });

  tearDown(() => store.close());

  group('AccountService', () {
    test('creates an account with a trimmed name and parsed start date', () {
      final result = accounts.create(name: '  Checking ', startDate: '2026-10-01', initialBalanceCents: 100000);

      expect(result.ok, isTrue);
      expect(result.data!.name, 'Checking');
      expect(result.data!.startDate, DateTime.utc(2026, 10, 1).millisecondsSinceEpoch);
      expect(accounts.list(), hasLength(1));
    });

    test('rejects empty name, bad date, and bad closing day', () {
      expect(accounts.create(name: ' ', startDate: '2026-10-01').code, OpErrorCode.invalidValue);
      expect(accounts.create(name: 'A', startDate: '2026-10-32').code, OpErrorCode.invalidValue);
      expect(accounts.create(name: 'A', startDate: '2026-10-01', closingDay: 0).code, OpErrorCode.invalidValue);
      expect(accounts.create(name: 'A', startDate: '2026-10-01', closingDay: 32).code, OpErrorCode.invalidValue);
    });

    test('updates name and sets and clears the closing day', () {
      final id = accounts.create(name: 'Card', startDate: '2026-10-01', closingDay: 23).data!.id;

      expect(accounts.update(id, name: 'Visa').data!.name, 'Visa');
      expect(accounts.setClosingDay(id, 15).data!.closingDay, 15);
      expect(accounts.setClosingDay(id, null).data!.closingDay, isNull);
    });

    test('keeps show in budget across updates and closing day changes', () {
      final id = accounts.create(name: 'PEA', startDate: '2026-10-01', onBudget: false).data!.id;
      expect(store.accounts.getById(id)!.showInBudget, isTrue);

      expect(accounts.update(id, showInBudget: false).data!.showInBudget, isFalse);
      expect(accounts.update(id, name: 'PEA Bourse').data!.showInBudget, isFalse);
      expect(accounts.setClosingDay(id, 15).data!.showInBudget, isFalse);
      expect(store.accounts.getById(id)!.showInBudget, isFalse);
    });

    test('refuses to delete an account with transactions', () {
      final id = accounts.create(name: 'Savings', startDate: '2026-10-01', onBudget: false).data!.id;
      transactions.create(accountId: id, amountCents: 500, date: '2026-10-05');

      expect(accounts.delete(id).code, OpErrorCode.objectInUse);
    });

    test('deletes an unused account', () {
      final id = accounts.create(name: 'Old', startDate: '2026-10-01').data!.id;

      expect(accounts.delete(id).ok, isTrue);
      expect(accounts.list(), isEmpty);
      expect(accounts.delete(id).code, OpErrorCode.notFound);
    });
  });

  group('AccountService archive', () {
    late String id;

    setUp(() => id = accounts.create(name: 'PEA', startDate: '2026-10-01', onBudget: false, note: 'Old').data!.id);

    test('archives an account with a zero balance and restores the same account', () {
      transactions
        ..create(accountId: id, amountCents: 500, date: '2026-10-05')
        ..create(accountId: id, amountCents: -500, date: '2026-10-06');

      expect(accounts.archive(id).data!.archived, isTrue);
      expect(accounts.listUnarchived(), isEmpty);
      expect(accounts.list().single.id, id);
      expect(accounts.setClosingDay(id, 15).data!.archived, isTrue);

      final restored = accounts.restore(id).data!;
      expect([restored.id, restored.name, restored.note, restored.archived], [id, 'PEA', 'Old', false]);
      expect(transactions.listByAccount(id), hasLength(2));
      expect(accounts.archive(id).data!.archived, isTrue);
    });

    test('rejects a balance other than zero and an unknown account', () {
      transactions.create(accountId: id, amountCents: 500, date: '2026-10-05');

      final result = accounts.archive(id);
      expect([result.code, result.message], [OpErrorCode.notAllowed, AccountStrings.archiveBalanceNotZero]);
      expect(store.accounts.getById(id)!.archived, isFalse);
      expect(accounts.archive('missing').code, OpErrorCode.notFound);
      expect(accounts.restore('missing').code, OpErrorCode.notFound);
    });

    test('removes only the plans after the current month', () {
      final now = DateTime.now();
      final current = BudgetMonth(year: now.year, month: now.month);
      for (final month in [current.previous(), current, current.next()]) {
        store.categoryPeriods.save(
          CategoryPeriod(id: '$month', categoryId: id, month: month.month, year: month.year, plannedCents: 5000),
        );
      }

      accounts.archive(id);

      expect(store.categoryPeriods.getAll().map((period) => period.id), ['${current.previous()}', '$current']);
    });

    test('keeps the initial balance and accepts other changes', () {
      accounts.archive(id);

      expect(accounts.update(id, initialBalanceCents: 100).message, AccountStrings.archivedBalanceLocked);
      expect(accounts.update(id, name: 'Old PEA', initialBalanceCents: 0).data!.name, 'Old PEA');
    });

    test('keeps the net worth history and the years with gains', () {
      transactions
        ..create(accountId: id, amountCents: 500, date: '2026-10-05')
        ..create(accountId: id, amountCents: -500, date: '2026-11-05');
      accounts.archive(id);

      expect(accounts.monthEndNetWorth('2026').data![9].netWorth.offBudgetCents, 500);
      expect(accounts.investmentGains('2026').data!.accounts.single.accountName, 'PEA');
      expect(accounts.investmentGains('2027').data!.accounts, isEmpty);
    });
  });

  group('AccountService duplicate names', () {
    test('rejects a second active account with the same name and onBudget', () {
      expect(accounts.create(name: 'Livrea A', startDate: '2026-10-01').ok, isTrue);

      final result = accounts.create(name: 'Livrea A', startDate: '2026-10-01');

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.invalidValue);
    });

    test('rejects a second active account with the same name in different case', () {
      expect(accounts.create(name: 'Livret A', startDate: '2026-10-01').ok, isTrue);

      final result = accounts.create(name: 'livret a', startDate: '2026-10-01');

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.invalidValue);
    });

    test('allows the same name in different onBudget groups', () {
      expect(accounts.create(name: 'Livrea A', startDate: '2026-10-01').ok, isTrue);

      final result = accounts.create(name: 'Livrea A', startDate: '2026-10-01', onBudget: false);

      expect(result.ok, isTrue);
    });

    test('allows reusing a name when the previous account is soft-deleted', () {
      final id = accounts.create(name: 'Livrea A', startDate: '2026-10-01').data!.id;
      expect(accounts.delete(id).ok, isTrue);

      final result = accounts.create(name: 'Livrea A', startDate: '2026-10-01');

      expect(result.ok, isTrue);
    });

    test('rejects renaming to duplicate an active account name within the same type', () {
      accounts.create(name: 'Livrea A', startDate: '2026-10-01');
      final id = accounts.create(name: 'Livrea B', startDate: '2026-10-01').data!.id;

      final result = accounts.update(id, name: 'Livrea A');

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.invalidValue);
      expect(store.accounts.getById(id)!.name, 'Livrea B');
    });
  });

  group('net worth', () {
    setUp(() {
      final checking = accounts.create(name: 'Checking', startDate: '2026-03-01', initialBalanceCents: 100000).data!.id;
      final savings = accounts
          .create(name: 'Savings', startDate: '2025-06-01', initialBalanceCents: 500000, onBudget: false)
          .data!
          .id;
      final food = categories.create(name: 'Food', type: 'expense').data!.id;
      final saving = categories.create(name: 'Emergency', type: 'saving').data!.id;

      transactions
        ..create(accountId: savings, amountCents: 1000, date: '2025-11-01')
        ..create(accountId: checking, amountCents: -20000, date: '2026-03-10', categoryId: food)
        ..create(accountId: checking, amountCents: -5000, date: '2026-05-31', categoryId: food)
        ..createTransfer(
          fromAccountId: checking,
          toAccountId: savings,
          amountCents: 30000,
          date: '2026-06-01',
          categoryId: saving,
        );
    });

    NetWorth at(List<MonthNetWorth> months, int month) => months.singleWhere((row) => row.month.month == month).netWorth;

    test('current net worth splits on and off budget', () {
      final netWorth = accounts.netWorth();

      expect(netWorth.onBudgetCents, 45000);
      expect(netWorth.offBudgetCents, 531000);
      expect(netWorth.totalCents, 576000);
    });

    test('month end balances follow the transaction dates', () {
      final months = accounts.monthEndNetWorth('2026').data!;

      expect(months, hasLength(BudgetMonth.monthsInYear));
      expect(months.first.month, const BudgetMonth(year: 2026, month: 1));
      expect(at(months, 3).onBudgetCents, 80000);
      expect(at(months, 5).onBudgetCents, 75000);
      expect(at(months, 6).onBudgetCents, 45000);
      expect(at(months, 6).offBudgetCents, 531000);
      expect(at(months, 12).totalCents, 576000);
    });

    test('initial balance counts from the start month', () {
      final months = accounts.monthEndNetWorth('2026').data!;

      expect(at(months, 2).onBudgetCents, 0);
      expect(at(months, 1).offBudgetCents, 501000);
      expect(at(accounts.monthEndNetWorth('2025').data!, 5).offBudgetCents, 0);
      expect(at(accounts.monthEndNetWorth('2025').data!, 6).offBudgetCents, 500000);
    });

    test('deleted transactions do not count', () {
      final checking = accounts.list().singleWhere((account) => account.name == 'Checking').id;
      final extra = transactions
          .create(
            accountId: checking,
            amountCents: -1000,
            date: '2026-07-01',
            categoryId: categories.listUserCategories().first.id,
          )
          .data!;
      transactions.delete(extra.id);

      expect(at(accounts.monthEndNetWorth('2026').data!, 7).onBudgetCents, 45000);
    });

    test('rejects a bad year', () {
      expect(accounts.monthEndNetWorth('26').code, OpErrorCode.invalidValue);
    });
  });

  group('CategoryService', () {
    test('creates a category from a type name', () {
      final result = categories.create(name: 'Groceries', type: 'expense', isRecurrent: true);

      expect(result.ok, isTrue);
      expect(result.data!.type, CategoryType.expense);
      expect(result.data!.isRecurrent, isTrue);
    });

    test('rejects an unknown type and an empty name', () {
      expect(categories.create(name: 'X', type: 'spending').code, OpErrorCode.invalidValue);
      expect(categories.create(name: '', type: 'expense').code, OpErrorCode.invalidValue);
    });

    test('System Envelope cannot be renamed or deleted', () {
      expect(categories.rename(Category.systemEnvelopeId, 'Other').code, OpErrorCode.notAllowed);
      expect(categories.delete(Category.systemEnvelopeId).code, OpErrorCode.notAllowed);
    });

    test('refuses to delete a category used by a transaction', () {
      final categoryId = categories.create(name: 'Food', type: 'expense').data!.id;
      final accountId = accounts.create(name: 'Checking', startDate: '2026-10-01').data!.id;
      transactions.create(accountId: accountId, amountCents: -500, date: '2026-10-05', categoryId: categoryId);

      expect(categories.delete(categoryId).code, OpErrorCode.objectInUse);
    });

    test('refuses to delete a category used by a plan', () {
      final categoryId = categories.create(name: 'Rent', type: 'expense').data!.id;
      store.categoryPeriods.save(
        CategoryPeriod(id: 'per_1', categoryId: categoryId, month: 11, year: 2026, plannedCents: 90000),
      );

      expect(categories.delete(categoryId).code, OpErrorCode.objectInUse);
    });

    test('deletes a category whose only plan is zero and removes that plan', () {
      final categoryId = categories.create(name: 'Old saving', type: 'saving').data!.id;
      store.categoryPeriods.save(
        CategoryPeriod(id: 'per_1', categoryId: categoryId, month: 1, year: 2027, plannedCents: 0),
      );

      expect(categories.delete(categoryId).ok, isTrue);
      expect(store.categoryPeriods.getById('per_1')!.deleted, isTrue);
    });

    test('archiving removes only the plans after the current month', () {
      final id = categories.create(name: 'Car insurance', type: 'expense').data!.id;
      final now = DateTime.now();
      final current = BudgetMonth(year: now.year, month: now.month);
      for (final month in [current.previous(), current, current.next()]) {
        store.categoryPeriods.save(
          CategoryPeriod(id: '$month', categoryId: id, month: month.month, year: month.year, plannedCents: 5000),
        );
      }

      expect(categories.archive(id).data!.archived, isTrue);

      expect(store.categoryPeriods.getAll().map((period) => period.id), ['${current.previous()}', '$current']);
      expect(categories.listUnarchivedCategories(), isEmpty);
      expect(categories.listUserCategories().single.id, id);
    });

    test('a restored category is the same category and can be archived again', () {
      final id = categories.create(name: 'Gifts', type: 'expense', isRecurrent: true, note: 'December').data!.id;
      categories.archive(id);

      final restored = categories.restore(id).data!;

      expect([restored.id, restored.name, restored.note], [id, 'Gifts', 'December']);
      expect([restored.isRecurrent, restored.archived], [true, false]);
      expect(categories.archive(id).data!.archived, isTrue);
    });

    test('archive rejects the System Envelope and an unknown category', () {
      expect(categories.archive(Category.systemEnvelopeId).code, OpErrorCode.notAllowed);
      expect(categories.archive('missing').code, OpErrorCode.notFound);
      expect(categories.restore('missing').code, OpErrorCode.notFound);
    });

    test('renames and deletes an unused category', () {
      final id = categories.create(name: 'Fun', type: 'expense').data!.id;

      expect(categories.rename(id, 'Leisure').data!.name, 'Leisure');
      expect(categories.delete(id).ok, isTrue);
      expect(categories.list().map((c) => c.id), isNot(contains(id)));
    });
  });
}
