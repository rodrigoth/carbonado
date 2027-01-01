import 'package:test/test.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Plan service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  const november = BudgetMonth(year: 2026, month: 11);
  const december = BudgetMonth(year: 2026, month: 12);
  const startDate = 1731700000000;
  const checking = Account(id: 'acc_checking', name: 'Checking', startDate: startDate);
  const savings = Account(id: 'acc_savings', name: 'Savings', onBudget: false, startDate: startDate);
  late LocalStore store;
  late PlanService plans;
  late String rent;
  late String groceries;
  late String gifts;

  setUp(() {
    store = LocalStore.inMemory();
    plans = PlanService(store, log);
    final categories = CategoryService(store, log);
    rent = categories.create(name: 'Rent', type: 'expense', isRecurrent: true).data!.id;
    groceries = categories.create(name: 'Groceries', type: 'expense', isRecurrent: true).data!.id;
    gifts = categories.create(name: 'Gifts', type: 'expense').data!.id;
    store.accounts
      ..save(checking)
      ..save(savings);
  });

  tearDown(() => store.close());

  group('setPlanned', () {
    test('uses a fixed id per category and month', () {
      final plan = plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000).data!;

      expect(plan.id, '$rent:2026-11');
      expect([plan.year, plan.month, plan.plannedCents], [2026, 11, 90000]);
    });

    test('setting again updates the same plan', () {
      plans
        ..setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000)
        ..setPlanned(categoryId: rent, month: '2026-11', amountCents: 95000);

      final month = plans.listMonth(november);
      expect(month, hasLength(1));
      expect(month.single.plannedCents, 95000);
    });

    test('setting a deleted plan brings it back', () {
      final plan = plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000).data!;
      store.categoryPeriods.softDelete(plan.id);

      final revived = plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 80000).data!;
      expect(revived.deleted, isFalse);
      expect(revived.plannedCents, 80000);
    });

    test('rejects bad month, negative amount, unknown category, and the System Envelope', () {
      expect(plans.setPlanned(categoryId: rent, month: '2026-13', amountCents: 1).code, OpErrorCode.invalidValue);
      expect(plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: -1).code, OpErrorCode.invalidValue);
      expect(plans.setPlanned(categoryId: 'missing', month: '2026-11', amountCents: 1).code, OpErrorCode.notFound);
      expect(
        plans.setPlanned(categoryId: Category.systemEnvelopeId, month: '2026-11', amountCents: 1).code,
        OpErrorCode.notAllowed,
      );
    });

    test('rejects an archived category until it is restored', () {
      final categories = CategoryService(store, log)..archive(rent);
      expect(plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 1).code, OpErrorCode.notAllowed);

      categories.restore(rent);
      expect(plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 1).ok, isTrue);
    });

    test('plans an off-budget account', () {
      plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 20000);

      final month = plans.listMonth(november);
      expect(month.single.categoryId, savings.id);
      expect(month.single.plannedCents, 20000);
    });

    test('rejects an archived account until it is restored', () {
      store.accounts.save(savings.copyWith(archived: true));
      expect(plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 1).code, OpErrorCode.notAllowed);

      store.accounts.save(savings);
      expect(plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 1).ok, isTrue);
    });

    test('rejects an on-budget account', () {
      expect(plans.setPlanned(categoryId: checking.id, month: '2026-11', amountCents: 1).code, OpErrorCode.notFound);
    });
  });

  group('copyRecurrent', () {
    test('copies recurrent plans and skips existing and non-recurrent ones', () {
      plans
        ..setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000)
        ..setPlanned(categoryId: groceries, month: '2026-11', amountCents: 40000)
        ..setPlanned(categoryId: gifts, month: '2026-11', amountCents: 10000)
        ..setPlanned(categoryId: groceries, month: '2026-12', amountCents: 50000);

      final copied = plans.copyRecurrent(from: '2026-11', to: '2026-12').data!;

      expect(copied.map((plan) => plan.categoryId), [rent]);
      final decemberPlans = {for (final plan in plans.listMonth(december)) plan.categoryId: plan.plannedCents};
      expect(decemberPlans, {rent: 90000, groceries: 50000});
    });

    test('running it twice copies nothing the second time', () {
      plans
        ..setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000)
        ..copyRecurrent(from: '2026-11', to: '2026-12');

      expect(plans.copyRecurrent(from: '2026-11', to: '2026-12').data, isEmpty);
    });

    test('skips archived categories', () {
      plans.setPlanned(categoryId: rent, month: '2026-11', amountCents: 90000);
      store.categories.save(store.categories.getById(rent)!.copyWith(archived: true));

      expect(plans.copyRecurrent(from: '2026-11', to: '2026-12').data, isEmpty);
    });

    test('copies off-budget account plans', () {
      plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 20000);

      final copied = plans.copyRecurrent(from: '2026-11', to: '2026-12').data!;

      expect(copied.map((plan) => plan.categoryId), [savings.id]);
      expect(plans.listMonth(december).single.plannedCents, 20000);
    });

    test('skips archived accounts', () {
      plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 20000);
      store.accounts.save(savings.copyWith(archived: true));

      expect(plans.copyRecurrent(from: '2026-11', to: '2026-12').data, isEmpty);
    });

    test('skips off-budget accounts hidden from the budget', () {
      plans.setPlanned(categoryId: savings.id, month: '2026-11', amountCents: 20000);
      store.accounts.save(savings.copyWith(showInBudget: false));

      expect(plans.copyRecurrent(from: '2026-11', to: '2026-12').data, isEmpty);
      expect(plans.listMonth(december), isEmpty);
    });

    test('rejects bad months', () {
      expect(plans.copyRecurrent(from: 'x', to: '2026-12').code, OpErrorCode.invalidValue);
      expect(plans.copyRecurrent(from: '2026-11', to: 'y').code, OpErrorCode.invalidValue);
    });
  });
}
