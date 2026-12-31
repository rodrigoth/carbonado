import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Asset allocation test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late ReconciliationService reconciliation;
  late String checking;
  late String insurance;

  setUp(() {
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log);
    reconciliation = ReconciliationService(store, log);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 100000).data!.id;
    insurance = accounts
        .create(name: 'Assurance-vie', startDate: '2026-10-01', onBudget: false, initialBalanceCents: 1000000)
        .data!
        .id;
  });

  tearDown(() => store.close());

  String invest(String name, int cents, List<String> classes) {
    final id = accounts
        .create(name: name, startDate: '2026-10-01', onBudget: false, initialBalanceCents: cents)
        .data!
        .id;
    expect(accounts.setAssetClasses(id, classes).ok, isTrue);
    return id;
  }

  List<String> allocation() {
    final result = accounts.assetAllocation();
    return [
      for (final line in result.lines)
        '${line.assetClass?.code} ${line.cents} ${Money.formatPercent(result.rateOf(line))}',
    ];
  }

  void deposit(int cents, String date) => expect(
    transactions
        .createTransfer(fromAccountId: checking, toAccountId: insurance, amountCents: cents, date: date)
        .ok,
    isTrue,
  );

  OpResult<Object?> reconcileClasses(List<String> amounts, String date, {bool adjust = true}) => reconciliation
      .reconcileClasses(accountId: insurance, assetAmounts: amounts, statementDate: date, adjust: adjust);

  test('the example of three investments', () {
    invest('Livret A', 600000, ['savings']);
    invest('PEA', 1000000, ['stocks']);
    accounts.setAssetClasses(insurance, ['guaranteed-funds:6000', 'stocks:4000']);

    deposit(20000, '2026-10-10');
    expect(allocation(), ['stocks 1408000 53.7%', 'guaranteed-funds 612000 23.4%', 'savings 600000 22.9%']);

    final result = reconciliation
        .reconcileClasses(
          accountId: insurance,
          assetAmounts: ['guaranteed-funds:6130', 'stocks:4270'],
          statementDate: '2026-10-31',
          adjust: true,
        )
        .data!;
    expect(result.adjustmentCents, 20000);
    expect(allocation(), ['stocks 1427000 54.1%', 'guaranteed-funds 613000 23.2%', 'savings 600000 22.7%']);

    reconciliation.reconcile(
      accountId: insurance,
      statementBalanceCents: 1050000,
      statementDate: '2026-11-30',
      adjust: true,
    );
    final split = store.accounts.getById(insurance)!.assetSplit.allocate(1050000);
    expect([for (final share in split) share.cents], [618894, 431106]);
  });

  test('an investment without a class is unclassified and a current account is left out', () {
    expect(allocation(), ['null 1000000 100.0%']);
  });

  test('investments without a positive balance are left out', () {
    invest('Loan', -500000, ['other']);
    invest('Empty', 0, ['bonds']);

    expect(allocation(), ['null 1000000 100.0%']);
  });

  test('the amounts of the classes always total the balance', () {
    accounts.setAssetClasses(insurance, ['stocks:3333.33', 'bonds:3333.33', 'cash:3333.34']);
    final split = store.accounts.getById(insurance)!.assetSplit;

    for (final cents in [1, 2, 100, 99999, 1234567, 999999999999999]) {
      expect(split.allocate(cents).fold(0, (sum, share) => sum + share.cents), cents);
    }
  });

  test('a mixed account can hold a class at zero', () {
    expect(accounts.setAssetClasses(insurance, ['guaranteed-funds:10000', 'stocks:0']).ok, isTrue);

    expect(store.accounts.getById(insurance)!.assetSplit.isMixed, isTrue);
    expect(allocation(), ['guaranteed-funds 1000000 100.0%']);
  });

  test('classes can be cleared', () {
    accounts
      ..setAssetClasses(insurance, ['stocks'])
      ..setAssetClasses(insurance, []);

    expect(allocation(), ['null 1000000 100.0%']);
  });

  test('wrong classes and amounts are refused', () {
    void refused(List<String> classes, String message) =>
        expect(accounts.setAssetClasses(insurance, classes).message, message);

    refused(
      ['gold'],
      AssetStrings.unknownClass('gold', [
        'stocks',
        'bonds',
        'real-estate',
        'crypto',
        'guaranteed-funds',
        'savings',
        'cash',
        'other',
      ]),
    );
    refused(['stocks:9000', 'cash:500'], AssetStrings.totalMismatch('€9,500.00', '€10,000.00'));
    refused(['stocks:11000', 'cash:-1000'], AssetStrings.amountNegative);
    refused(['stocks:0', 'cash:0'], AssetStrings.totalZero);
    refused(['stocks', 'cash'], MoneyStrings.invalidAmount(''));
    expect(accounts.setAssetClasses(insurance, ['cash:5000', 'cash:5000']).code, OpErrorCode.invalidValue);
    expect(accounts.setAssetClasses(checking, ['cash']).code, OpErrorCode.notAllowed);
    expect(store.accounts.getById(insurance)!.assetSplit.isUnclassified, isTrue);
  });

  test('a saved class that is not known counts as other', () {
    store.database.db.execute("UPDATE accounts SET asset_split = 'unknown:600000,stocks:400000' WHERE id = ?", [insurance]);

    expect(allocation(), ['other 600000 60.0%', 'stocks 400000 40.0%']);
  });

  test('amounts can use a decimal comma', () {
    expect(accounts.setAssetClasses(insurance, ['stocks:9500,50', 'cash:499,50']).ok, isTrue);

    expect(store.accounts.getById(insurance)!.assetSplit.encode(), 'stocks:950050,cash:49950');
  });

  test('a current account cannot be reconciled by class', () {
    final result = reconciliation.reconcileClasses(
      accountId: checking,
      assetAmounts: ['cash:1000'],
      statementDate: '2026-10-31',
    );

    expect(result.code, OpErrorCode.notAllowed);
  });

  test('a mismatch or an older statement does not change the split', () {
    accounts.setAssetClasses(insurance, ['guaranteed-funds:6000', 'stocks:4000']);

    reconcileClasses(['guaranteed-funds:5000', 'stocks:6000'], '2026-11-30', adjust: false);
    expect(allocation(), ['guaranteed-funds 600000 60.0%', 'stocks 400000 40.0%']);

    reconcileClasses(['guaranteed-funds:5000', 'stocks:5000'], '2026-11-30');
    reconcileClasses(['guaranteed-funds:9000', 'stocks:1000'], '2026-10-31');
    expect(allocation(), ['stocks 500000 50.0%', 'guaranteed-funds 500000 50.0%']);
  });

  test('other changes of the account keep the split', () {
    accounts
      ..setAssetClasses(insurance, ['guaranteed-funds:6000', 'stocks:4000'])
      ..setClosingDay(insurance, 15)
      ..update(insurance, name: 'Contract');

    expect(allocation(), ['guaranteed-funds 600000 60.0%', 'stocks 400000 40.0%']);
  });

  test('the history shows the classes by name', () {
    accounts
      ..setAssetClasses(insurance, ['stocks'])
      ..setAssetClasses(insurance, ['guaranteed-funds:6000', 'stocks:4000']);

    final line = HistoryService(store, log).list().data!.first;
    expect(line.text, contains('Guaranteed funds €6,000.00, Stocks €4,000.00'));
  });
}
