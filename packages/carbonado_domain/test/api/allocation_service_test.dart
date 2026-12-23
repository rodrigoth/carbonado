import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/allocation_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/budget_setting.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/dto/investment/target_percent_input.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Allocation service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late InvestmentService investments;
  late AllocationService service;

  String addAccount(String name) => accounts.create(name: name, startDate: '2026-10-01', onBudget: false).data!.id;

  String addHolding(String accountId, String name, AssetClass assetClass, int cents, {String month = '2026-12'}) {
    final id = investments.create(accountId: accountId, name: name, assetClass: assetClass.name).data!.id;
    final saved = investments.save(
      accountId: accountId,
      month: month,
      amounts: [InvestmentAmountInput(investmentId: id, amountCents: cents)],
    );
    expect(saved.ok, isTrue);
    return id;
  }

  void addExample() {
    final pea = addAccount('PEA');
    addHolding(pea, 'ETF World', AssetClass.equities, 900000);
    addHolding(addAccount('CTO'), 'ETF US', AssetClass.equities, 200000);
    addHolding(addAccount('Assurance-vie 1'), 'Fonds euros A', AssetClass.fondsEuros, 700000);
    addHolding(addAccount('SCPI'), 'SCPI A', AssetClass.realEstate, 300000);
    final second = addAccount('Assurance-vie 2');
    addHolding(second, 'Bond fund', AssetClass.bonds, 150000, month: '2026-11');
    addHolding(second, 'SCPI B', AssetClass.realEstate, 150000);
    addHolding(addAccount('Livret'), 'Livret A', AssetClass.cash, 600000);
  }

  OpErrorCode? setTarget(Map<String, int> percents) => service.setTarget([
    for (final MapEntry(key: assetClass, value: percent) in percents.entries)
      TargetPercentInput(assetClass: assetClass, percent: percent),
  ]).code;

  const exampleTarget = {'equities': 40, 'realEstate': 15, 'bonds': 10, 'fondsEuros': 20, 'cash': 15};

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    investments = InvestmentService(store, log, now: () => DateTime(2026, 12, 23));
    service = AllocationService(store, log, investments);
  });

  tearDown(() => store.close());

  group('pyramid', () {
    test('adds each asset class across the accounts, from the riskiest to the safest', () {
      addExample();

      final allocation = service.current();

      expect(allocation.totalCents, 3000000);
      expect(
        [for (final level in allocation.levels) level.assetClass],
        [
          AssetClass.crypto,
          AssetClass.equities,
          AssetClass.realEstate,
          AssetClass.bonds,
          AssetClass.fondsEuros,
          AssetClass.cash,
        ],
      );
      expect([for (final level in allocation.levels) level.amountCents], [0, 1100000, 450000, 150000, 700000, 600000]);
      expect([for (final level in allocation.levels) level.shareTenths], [0, 367, 150, 50, 233, 200]);
      expect([for (final level in allocation.levels) level.targetPercent], everyElement(isNull));
    });

    test('lists the holdings with their account and the month of the amount', () {
      addExample();

      final holding = service.current().holdings.firstWhere(
        (holding) => holding.position.investment.name == 'Bond fund',
      );

      expect(holding.account.name, 'Assurance-vie 2');
      expect(holding.position.amountMonth.toString(), '2026-11');
    });

    test('leaves out sold holdings, deleted accounts and accounts without holdings', () {
      final pea = addAccount('PEA');
      addHolding(pea, 'ETF World', AssetClass.equities, 100000);
      addHolding(pea, 'Sold', AssetClass.bonds, 0);
      accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 500000);
      final closed = accounts
          .create(name: 'Closed', startDate: '2026-10-01', onBudget: false, initialBalanceCents: 300000)
          .data!
          .id;
      addHolding(closed, 'Old fund', AssetClass.cash, 300000);
      expect(accounts.delete(closed).ok, isTrue);

      final allocation = service.current();

      expect(allocation.totalCents, 100000);
      expect(allocation.holdings.single.position.investment.name, 'ETF World');
    });

    test('is empty without holdings', () {
      final allocation = service.current();

      expect(allocation.totalCents, 0);
      expect([for (final level in allocation.levels) level.shareTenths], everyElement(0));
    });
  });

  group('risk', () {
    test('groups the asset classes in three parts that total 100%', () {
      addExample();

      final risks = service.current().risks;

      expect([risks.lowPercent, risks.mediumPercent, risks.highPercent], [43, 20, 37]);
    });

    test('crypto counts as high risk', () {
      addExample();
      addHolding(addAccount('Wallet'), 'Bitcoin', AssetClass.crypto, 3000000);

      final risks = service.current().risks;

      expect([risks.lowPercent, risks.mediumPercent, risks.highPercent], [22, 10, 68]);
    });

    test('each asset class has its own level', () {
      expect(
        {for (final assetClass in AssetClass.values) assetClass: assetClass.risk},
        {
          AssetClass.crypto: RiskLevel.veryHigh,
          AssetClass.equities: RiskLevel.high,
          AssetClass.realEstate: RiskLevel.medium,
          AssetClass.bonds: RiskLevel.medium,
          AssetClass.fondsEuros: RiskLevel.low,
          AssetClass.cash: RiskLevel.veryLow,
        },
      );
    });

    test('every asset class and level has a text', () {
      for (final assetClass in AssetClass.values) {
        expect(InvestmentStrings.riskExplanations[assetClass.name], isNotEmpty);
        expect(InvestmentStrings.riskLevels[assetClass.risk.name], isNotEmpty);
      }
    });
  });

  group('target', () {
    test('is saved and shown on the levels', () {
      expect(service.target(), isNull);
      expect(setTarget(exampleTarget), isNull);

      expect(service.target()!.percentOf(AssetClass.equities), 40);
      expect(service.target()!.percentOf(AssetClass.crypto), 0);
      expect([for (final level in service.current().levels) level.targetPercent], [0, 40, 15, 10, 20, 15]);
    });

    test('starts with the current percentages and totals 100%', () {
      addExample();

      final target = service.startingTarget();

      expect([for (final assetClass in AssetClass.values) target.percentOf(assetClass)], [0, 37, 15, 5, 23, 20]);
      expect(service.target(), isNull);
    });

    test('is refused with bad values and keeps the one from before', () {
      setTarget(exampleTarget);

      expect(setTarget({'equities': 60, 'cash': 39}), OpErrorCode.invalidValue);
      expect(setTarget({'equities': 60, 'cash': 50}), OpErrorCode.invalidValue);
      expect(setTarget({'equities': 110, 'cash': -10}), OpErrorCode.invalidValue);
      const huge = 9223372036854775807;
      expect(setTarget({'crypto': huge, 'equities': huge, 'realEstate': 102}), OpErrorCode.invalidValue);
      expect(setTarget({'gold': 100}), OpErrorCode.invalidValue);
      expect(setTarget({'equities': 40, ' equities': 60, 'cash': 40}), OpErrorCode.invalidValue);
      expect(service.target()!.percentOf(AssetClass.equities), 40);
    });

    test('is readable in the history', () {
      setTarget({'equities': 60, 'cash': 40});

      final line = HistoryService(store, log).list(table: Tables.budgetSettings).data!.single;

      expect(line.item, HistoryStrings.setting(HistoryStrings.settingNames[AllocationService.targetKey]!));
      expect(line.text, endsWith(': equities 60%, cash 40%'));
    });

    test('does not change how another setting is shown in the history', () {
      store.budgetSettings.save(const BudgetSetting(key: 'currency', value: 'EUR'));

      final line = HistoryService(store, log).list(table: Tables.budgetSettings).data!.single;

      expect(line.text, endsWith(': EUR'));
    });
  });

  group('monthly split', () {
    List<int> split(int cents) => [for (final part in service.split(cents).data!) part.amountCents];

    test('fills the asset classes below their target, in proportion to the gap', () {
      addExample();
      setTarget(exampleTarget);

      expect(split(100000), [0, 44444, 4762, 50794, 0, 0]);
    });

    test('always totals the amount', () {
      addExample();
      setTarget(exampleTarget);

      for (final cents in [1, 2, 7, 99, 12345, 100001, 987654321]) {
        expect(split(cents).fold(0, (sum, part) => sum + part), cents);
      }
    });

    test('follows the target without holdings', () {
      setTarget({'equities': 60, 'cash': 40});

      expect(split(10000), [0, 6000, 0, 0, 0, 4000]);
    });

    test('needs a target and a positive amount', () {
      expect(service.split(100).code, OpErrorCode.notAllowed);
      setTarget(exampleTarget);
      expect(service.split(0).code, OpErrorCode.invalidValue);
    });
  });
}
