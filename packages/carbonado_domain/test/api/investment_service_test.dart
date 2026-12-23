import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/investment_adjustments.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Investment service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late InvestmentService service;
  late DateTime now;
  late String checking;
  late String pea;
  late String world;
  late String europe;

  String addHolding(String name, {String assetClass = 'equities'}) =>
      service.create(accountId: pea, name: name, assetClass: assetClass).data!.id;

  InvestmentAmountInput amount(String id, int cents) => InvestmentAmountInput(investmentId: id, amountCents: cents);

  int balanceOn(String date) =>
      store.accounts.getById(pea)!.initialBalanceCents + store.transactions.sumThrough(pea, DayDate.parseToMs(date)!);

  int? amountIn(String month, String name) => service
      .listMonth(accountId: pea, month: month, includeSold: true)
      .data!
      .where((position) => position.investment.name == name)
      .firstOrNull
      ?.amountCents;

  List<String> shownIn(String month, {bool includeSold = false}) => [
    for (final position in service.listMonth(accountId: pea, month: month, includeSold: includeSold).data!)
      position.investment.name,
  ];

  void saveAll(String month, {required int worldCents, required int europeCents}) => expect(
    service.save(accountId: pea, month: month, amounts: [amount(world, worldCents), amount(europe, europeCents)]).ok,
    isTrue,
  );

  setUp(() {
    now = DateTime(2026, 12, 23);
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log, now: () => now);
    service = InvestmentService(store, log, now: () => now);
    checking = accounts.create(name: 'Checking', startDate: '2026-10-01', initialBalanceCents: 1000000).data!.id;
    final account = accounts
        .create(name: 'PEA', startDate: '2026-10-01', onBudget: false, initialBalanceCents: 700000)
        .data!;
    pea = account.id;
    store.accounts.save(account.copyWith(accountType: AccountType.pea));
    world = addHolding('ETF World');
    europe = addHolding('ETF Europe');
  });

  tearDown(() => store.close());

  group('transfers and cash', () {
    OpResult<List<Transaction>> withdraw(int cents, {String date = '2026-12-20', String? line}) =>
        transactions.createTransfer(
          fromAccountId: pea,
          toAccountId: checking,
          amountCents: cents,
          date: date,
          toImportFingerprint: line,
        );
    OpResult<List<Transaction>> deposit(int cents, {String date = '2026-12-20'}) =>
        transactions.createTransfer(fromAccountId: checking, toAccountId: pea, amountCents: cents, date: date);
    int? cash([String month = '2026-12']) => amountIn(month, InvestmentStrings.cashName);

    test('a withdrawal needs a sale first and lowers the balance once', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      expect(withdraw(20000).code, OpErrorCode.invalidValue);
      service.sell(investmentId: world, month: '2026-12', receivedCents: 20000, sellAll: false);
      expect(balanceOn('2026-12-23'), 50000);

      expect(withdraw(20000).ok, isTrue);
      expect([amountIn('2026-12', 'ETF World'), cash()], [30000, 0]);
      expect(balanceOn('2026-12-23'), 30000);
      expect(withdraw(100).code, OpErrorCode.invalidValue);
    });

    test('a deposit goes to the cash, and an edit or a delete corrects it', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      final rows = deposit(20000).data!;
      expect([cash(), balanceOn('2026-12-23')], [20000, 70000]);

      transactions.update(rows[0].id, amountCents: -30000);
      expect([cash(), balanceOn('2026-12-23')], [30000, 80000]);

      transactions.delete(rows[1].id);
      expect([cash(), balanceOn('2026-12-23')], [0, 50000]);
    });

    test('a deposit after the amounts of an earlier month changes only the later month', () {
      saveAll('2026-11', worldCents: 50000, europeCents: 0);
      deposit(20000);

      expect([cash('2026-11'), cash()], [null, 20000]);
      expect([balanceOn('2026-11-30'), balanceOn('2026-12-23')], [50000, 70000]);
    });

    test('a transfer does not change the amounts entered for a later month', () {
      saveAll('2026-10', worldCents: 50000, europeCents: 0);
      deposit(10000, date: '2026-10-15');
      final cashId = service.list(pea).firstWhere((holding) => holding.name == InvestmentStrings.cashName).id;
      service.save(accountId: pea, month: '2026-12', amounts: [amount(cashId, 10000)]);
      deposit(20000, date: '2026-11-15');

      expect([cash('2026-10'), cash('2026-11'), cash()], [10000, 30000, 10000]);
      expect([balanceOn('2026-11-30'), balanceOn('2026-12-23')], [80000, 60000]);
    });

    test('a late transfer keeps the balance of a later month entered without cash', () {
      saveAll('2026-10', worldCents: 50000, europeCents: 0);
      saveAll('2026-11', worldCents: 60000, europeCents: 0);
      final result = deposit(20000, date: '2026-10-15');

      expect(result.warning, TransactionStrings.laterAmounts('PEA'));
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [70000, 60000]);
      transactions.delete(result.data!.first.id);
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [50000, 60000]);
    });

    test('a new date moves the cash between the months and keeps the last balance', () {
      saveAll('2026-10', worldCents: 50000, europeCents: 0);
      final rows = deposit(20000).data!;

      transactions.update(rows[1].id, date: '2026-11-10');
      expect([cash('2026-11'), cash()], [20000, 20000]);
      expect([balanceOn('2026-11-30'), balanceOn('2026-12-23')], [70000, 70000]);

      transactions.update(rows[1].id, date: '2026-12-10');
      expect([cash('2026-11'), cash()], [0, 20000]);
      expect([balanceOn('2026-11-30'), balanceOn('2026-12-23')], [50000, 70000]);
    });

    test('a future transfer does not change the amounts', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      final rows = deposit(20000).data!;

      transactions.update(rows[1].id, date: '2027-01-10');
      expect([cash(), balanceOn('2026-12-23')], [0, 50000]);
      deposit(20000, date: '2027-01-10');
      expect(cash(), 0);
    });

    test('an import is not refused and asks to update the amounts', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      final result = withdraw(20000, line: 'line');

      expect([result.ok, result.warning], [true, TransactionStrings.amountsOutdated('PEA')]);
      transactions.delete(result.data!.first.id);
      expect([cash(), balanceOn('2026-12-23')], [null, 50000]);
    });

    test('deleting a deposit already invested asks to update the amounts', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      final rows = deposit(20000).data!;
      final cashId = service.list(pea).firstWhere((holding) => holding.name == InvestmentStrings.cashName).id;
      service.save(accountId: pea, month: '2026-12', amounts: [amount(cashId, 0), amount(world, 70000)]);

      expect(transactions.delete(rows[0].id).warning, TransactionStrings.amountsOutdated('PEA'));
      expect(balanceOn('2026-12-23'), 70000);
    });

    test('a livret changes its cash directly', () {
      final livret = accounts
          .create(
            name: 'Livret A',
            startDate: '2026-10-01',
            onBudget: false,
            accountType: 'livret',
            initialBalanceCents: 100000,
          )
          .data!
          .id;
      final id = service.create(accountId: livret, name: 'Livret A', assetClass: 'cash').data!.id;
      service.save(accountId: livret, month: '2026-12', amounts: [amount(id, 103000)]);
      OpResult<List<Transaction>> take(int cents) => transactions.createTransfer(
        fromAccountId: livret,
        toAccountId: checking,
        amountCents: cents,
        date: '2026-12-20',
      );

      expect(take(103001).code, OpErrorCode.invalidValue);
      expect(take(3000).ok, isTrue);
      expect(service.listMonth(accountId: livret, month: '2026-12').data!.single.amountCents, 100000);
      expect(100000 + store.transactions.sumByAccount(livret), 100000);
    });

    test('a reconciled month keeps the balance equal to the amounts', () {
      saveAll('2026-12', worldCents: 50000, europeCents: 0);
      ReconciliationService(
        store,
        log,
      ).reconcile(accountId: pea, statementDate: '2026-12-23', statementBalanceCents: 50000);
      deposit(20000);

      expect([cash(), balanceOn('2026-12-23')], [20000, 70000]);
    });
  });

  group('holdings', () {
    test('are created, updated and cleared of their ISIN', () {
      final created = service
          .create(accountId: pea, name: ' ETF DCAM ', assetClass: 'equities', isin: 'fr001400u5q4')
          .data!;
      expect(created.name, 'ETF DCAM');
      expect(created.isin, 'FR001400U5Q4');

      final updated = service.update(created.id, name: 'Bond ETF', assetClass: 'bonds').data!;
      expect(updated.name, 'Bond ETF');
      expect(updated.assetClass, AssetClass.bonds);
      expect(updated.isin, 'FR001400U5Q4');
      expect(service.update(created.id, isin: '').data!.isin, isNull);
    });

    test('are refused with bad values', () {
      OpErrorCode? create({String? accountId, String name = 'New', String assetClass = 'equities', String isin = ''}) =>
          service.create(accountId: accountId ?? pea, name: name, assetClass: assetClass, isin: isin).code;

      expect(create(name: ' '), OpErrorCode.invalidValue);
      expect(create(name: 'x' * (Investment.nameMaxLength + 1)), OpErrorCode.invalidValue);
      expect(create(name: 'etf world'), OpErrorCode.invalidValue);
      expect(create(assetClass: 'gold'), OpErrorCode.invalidValue);
      expect(create(isin: 'FR00'), OpErrorCode.invalidValue);
      expect(create(accountId: checking), OpErrorCode.notAllowed);
      expect(create(accountId: 'missing'), OpErrorCode.notFound);
    });
  });

  group('monthly amounts', () {
    test('a preview gives the balances and writes nothing', () {
      final rows = store.database.db.select('SELECT COUNT(*) AS count FROM blocks').first['count'];

      final preview = service
          .preview(accountId: pea, month: '2026-12', amounts: [amount(world, 600000), amount(europe, 200000)])
          .data!;

      expect(preview.currentBalanceCents, 700000);
      expect(preview.newBalanceCents, 800000);
      expect(preview.adjustmentCents, 100000);
      expect(balanceOn('2026-12-31'), 700000);
      expect(store.database.db.select('SELECT COUNT(*) AS count FROM blocks').first['count'], rows);
    });

    test('saving gives the previewed balance, and the transfers are not in the adjustment', () {
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      transactions.createTransfer(fromAccountId: checking, toAccountId: pea, amountCents: 20000, date: '2026-12-05');
      final cashId = service.list(pea).firstWhere((holding) => holding.name == InvestmentStrings.cashName).id;
      final amounts = [amount(world, 600000), amount(europe, 200000), amount(cashId, 0)];

      final preview = service.preview(accountId: pea, month: '2026-12', amounts: amounts).data!;
      final saved = service.save(accountId: pea, month: '2026-12', amounts: amounts).data!;

      expect(preview.adjustmentCents, 15000);
      expect(saved.adjustmentCents, preview.adjustmentCents);
      expect(balanceOn('2026-11-30'), 765000);
      expect(balanceOn('2026-12-31'), 800000);
    });

    test('the adjustment is dated the last day of the month, or today in the current month', () {
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      saveAll('2026-12', worldCents: 600000, europeCents: 200000);

      final dates = [for (final row in transactions.listByAccount(pea)) DayDate.format(row.dateOccurred)];
      expect(dates, ['2026-11-30', '2026-12-23']);
    });

    test('entering a month again replaces its amounts and keeps one adjustment', () {
      saveAll('2026-12', worldCents: 600000, europeCents: 200000);
      now = DateTime(2027, 1, 3);
      saveAll('2026-12', worldCents: 610000, europeCents: 200000);

      final adjustment = transactions.listByAccount(pea).single;
      expect(adjustment.amountCents, 110000);
      expect(DayDate.format(adjustment.dateOccurred), '2026-12-31');
      expect(amountIn('2026-12', 'ETF World'), 610000);
    });

    test('a holding that is not entered keeps its last known amount', () {
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      service.save(accountId: pea, month: '2026-12', amounts: [amount(world, 600000)]);

      final positions = service.listMonth(accountId: pea, month: '2026-12').data!;
      expect(positions.firstWhere((position) => position.investment.id == europe).amountMonth.toString(), '2026-11');
      expect(balanceOn('2026-12-31'), 795000);
    });

    test('an unchanged balance adds no visible adjustment', () {
      saveAll('2026-12', worldCents: 500000, europeCents: 200000);

      expect(transactions.listByAccount(pea), isEmpty);
      expect(balanceOn('2026-12-31'), 700000);
    });

    test('the budget does not change', () {
      final budget = BudgetService(store, log);
      List<int> totals() {
        final month = budget.month('2026-12').data!;
        return [month.leftoverCents, for (final line in month.lines) line.realCents];
      }

      final before = totals();

      saveAll('2026-12', worldCents: 600000, europeCents: 200000);

      expect(totals(), before);
      final adjustment = transactions.listByAccount(pea).single;
      expect(adjustment.categoryId, isNull);
      expect(adjustment.isSystem, isTrue);
      expect([adjustment.budgetYear, adjustment.budgetMonth], [2026, 12]);
    });

    test('bad amounts and months are refused', () {
      OpErrorCode? save(String month, List<InvestmentAmountInput> amounts) =>
          service.save(accountId: pea, month: month, amounts: amounts).code;

      expect(save('2026-12', []), OpErrorCode.invalidValue);
      expect(save('2026-12', [amount(world, -1)]), OpErrorCode.invalidValue);
      expect(save('2026-12', [amount(world, 1), amount(world, 2)]), OpErrorCode.invalidValue);
      expect(save('2026-13', [amount(world, 1)]), OpErrorCode.invalidValue);
      expect(save('2027-01', [amount(world, 1)]), OpErrorCode.invalidValue);
      expect(save('2026-09', [amount(world, 1)]), OpErrorCode.invalidValue);
      expect(save('2026-12', [amount('missing', 1)]), OpErrorCode.notFound);
    });
  });

  group('adjustments changed by the user', () {
    test('only the notes of an adjustment can be changed', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      final id = transactions.listByAccount(pea).single.id;

      for (final refused in [
        transactions.delete(id),
        transactions.update(id, amountCents: 1234),
        transactions.update(id, date: '2026-12-05'),
      ]) {
        expect(refused.code, OpErrorCode.notAllowed);
        expect(refused.message, InvestmentStrings.adjustmentCalculated);
      }

      expect(transactions.update(id, notes: 'Checked').ok, isTrue);
      expect(balanceOn('2026-10-31'), 690000);
    });
  });

  group('recalculation', () {
    test('a late transaction keeps the balances of the months entered', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      final interest = transactions.create(accountId: pea, amountCents: 20000, date: '2026-10-15').data!;
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [690000, 765000]);

      transactions.update(interest.id, amountCents: 30000, date: '2026-11-15');
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [690000, 765000]);

      transactions.delete(interest.id);
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [690000, 765000]);
    });

    test('a transaction on the day of the adjustment is part of the amount, a later one is added', () {
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      transactions.create(accountId: pea, amountCents: 20000, date: '2026-11-30');
      expect(balanceOn('2026-11-30'), 765000);

      transactions.create(accountId: pea, amountCents: 20000, date: '2026-12-01');
      expect(balanceOn('2026-12-01'), 785000);
    });

    test('a transfer that takes the date of an import moves its cash', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      transactions.createTransfer(fromAccountId: checking, toAccountId: pea, amountCents: 20000, date: '2026-11-02');
      final imports = ImportService(store, log)
        ..saveProfile(
          accountId: pea,
          delimiter: ';',
          dateColumn: 1,
          dateFormat: 'yyyy-MM-dd',
          amountColumn: 2,
          payeeColumns: const [3],
        )
        ..stage(pea, Uint8List.fromList(utf8.encode('Date;Amount;Payee\n2026-10-31;200,00;Transfer\n')));

      expect(imports.link(imports.list().single.row.id).ok, isTrue);

      expect(amountIn('2026-10', InvestmentStrings.cashName), 20000);
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [710000, 710000]);
    });

    test('a new initial balance keeps the balances and the dates of the adjustments', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      final date = transactions.listByAccount(pea).single.dateOccurred;

      accounts.update(pea, initialBalanceCents: 600000);

      expect(balanceOn('2026-10-31'), 690000);
      expect(transactions.listByAccount(pea).single.dateOccurred, date);
    });

    test('a reconciled month does not change and the next one is corrected', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      final reconciliation = ReconciliationService(store, log)
        ..reconcile(accountId: pea, statementBalanceCents: 690000, statementDate: '2026-10-31');
      final status = InvestmentStatusService(store, service);
      final locked = transactions.listByAccount(pea).first;
      expect(status.lockedMonths(), isEmpty);

      transactions.create(accountId: pea, amountCents: 20000, date: '2026-10-15');

      expect(store.transactions.getById(locked.id)!.amountCents, locked.amountCents);
      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [710000, 765000]);
      final month = status.lockedMonths().single;
      expect('${month.accountName} ${month.month}', 'PEA 2026-10');
      expect([month.balanceCents, month.holdingsCents], [710000, 690000]);

      final unlocked = reconciliation.unlock(locked.id).data!;

      expect(unlocked.amountCents, store.transactions.getById(locked.id)!.amountCents);

      expect(balanceOn('2026-10-31'), 690000);
      expect(status.lockedMonths(), isEmpty);
    });

    test('a reconciled month without an adjustment shows a line of zero that locks it', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 200000);
      final reconciliation = ReconciliationService(store, log);
      expect(transactions.listByAccount(pea), isEmpty);

      final result = reconciliation.reconcile(
        accountId: pea,
        statementBalanceCents: 700000,
        statementDate: '2026-10-31',
      );

      final line = transactions.listByAccount(pea).single;
      expect(result.data!.lockedCount, 1);
      expect([line.amountCents, line.isReconciled], [0, true]);
      expect(
        service.preview(accountId: pea, month: '2026-10', amounts: [amount(world, 1)]).message,
        InvestmentStrings.monthLocked,
      );
      expect(transactions.update(line.id, amountCents: 0, notes: 'Checked').ok, isTrue);
      expect(service.delete(europe).code, OpErrorCode.notAllowed);
      expect(service.save(accountId: pea, month: '2026-10', amounts: [amount(world, 1)]).code, OpErrorCode.notAllowed);

      accounts.update(pea, initialBalanceCents: 650000);
      expect(balanceOn('2026-10-31'), 650000);
      expect(InvestmentStatusService(store, service).lockedMonths().single.holdingsCents, 700000);

      reconciliation.unlock(line.id);
      expect(balanceOn('2026-10-31'), 700000);
      expect(InvestmentStatusService(store, service).lockedMonths(), isEmpty);
    });

    test('a line of zero is not shown for a month without amounts', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 200000);
      service
        ..delete(world)
        ..delete(europe);

      ReconciliationService(
        store,
        log,
      ).reconcile(accountId: pea, statementBalanceCents: 700000, statementDate: '2026-10-31');

      expect(transactions.listByAccount(pea), isEmpty);
    });

    test('a visible adjustment of a month without amounts is restored after it is reconciled', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      final line = transactions.listByAccount(pea).single;
      store.investments
        ..softDelete(world)
        ..softDelete(europe);
      ReconciliationService(
        store,
        log,
      ).reconcile(accountId: pea, statementBalanceCents: 690000, statementDate: '2026-10-31');
      store.transactions.save(store.transactions.getById(line.id)!.copyWith(amountCents: 1));

      InvestmentAdjustments(store).recalculateAll();

      expect(balanceOn('2026-10-31'), 690000);
    });

    test('a locked month that is not visible is unlocked when its amounts are entered again', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      final line = transactions.listByAccount(pea).single;
      store.transactions.save(line.copyWith(amountCents: 0, isReconciled: true, deleted: true));
      transactions.create(accountId: pea, amountCents: 100, date: '2026-10-05');
      expect(balanceOn('2026-10-31'), 700100);

      saveAll('2026-10', worldCents: 500000, europeCents: 190000);

      expect(balanceOn('2026-10-31'), 690000);
      expect(store.transactions.getById(line.id)!.isReconciled, isFalse);
    });

    test('an adjustment reconciled without a full record is left as it is', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      final line = transactions.listByAccount(pea).single;
      store.transactions.save(line.copyWith(isReconciled: true));

      InvestmentAdjustments(store).recalculateAll();

      expect(balanceOn('2026-10-31'), 690000);
    });

    test('an adjustment of a reconciliation keeps the later months', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      ReconciliationService(
        store,
        log,
      ).reconcile(accountId: pea, statementBalanceCents: 680000, statementDate: '2026-10-31', adjust: true);

      expect([balanceOn('2026-10-31'), balanceOn('2026-11-30')], [680000, 765000]);
    });

    test('a recalculation without changes writes nothing', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      final before = store.blocks.last(store.deviceId)!.index;

      InvestmentAdjustments(store).recalculateAll();

      expect(store.blocks.last(store.deviceId)!.index, before);
    });
  });

  test('a failed write keeps the amounts and the balance from before', () {
    saveAll('2026-11', worldCents: 570000, europeCents: 195000);
    store.database.db.execute(
      'CREATE TRIGGER refuse BEFORE INSERT ON ${Tables.transactions} '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );

    final failed = service.save(accountId: pea, month: '2026-12', amounts: [amount(world, 600000)]);

    expect(failed.code, OpErrorCode.repositoryFailure);
    expect(amountIn('2026-12', 'ETF World'), 570000);
    expect(balanceOn('2026-12-31'), 765000);
  });

  group('past months', () {
    test('a correction keeps the later balances', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      saveAll('2026-12', worldCents: 600000, europeCents: 200000);

      saveAll('2026-10', worldCents: 510000, europeCents: 190000);

      expect(balanceOn('2026-10-31'), 700000);
      expect(balanceOn('2026-11-30'), 765000);
      expect(balanceOn('2026-12-31'), 800000);
    });

    test('a correction reaches a later month that uses the last known amount', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      service.save(accountId: pea, month: '2026-11', amounts: [amount(world, 570000)]);

      saveAll('2026-10', worldCents: 500000, europeCents: 200000);

      expect(balanceOn('2026-11-30'), 770000);
    });

    test('a correction keeps a transfer made after a month without a visible adjustment', () {
      now = DateTime(2026, 11, 20);
      saveAll('2026-11', worldCents: 500000, europeCents: 200000);
      transactions.createTransfer(fromAccountId: checking, toAccountId: pea, amountCents: 20000, date: '2026-11-25');
      now = DateTime(2026, 12, 23);

      saveAll('2026-10', worldCents: 480000, europeCents: 200000);

      expect(balanceOn('2026-10-31'), 680000);
      expect(balanceOn('2026-11-20'), 700000);
      expect(balanceOn('2026-11-30'), 720000);
    });

    test('a reconciled adjustment of a later month refuses the correction', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      final reconciliation = ReconciliationService(store, log)
        ..reconcile(accountId: pea, statementBalanceCents: 765000, statementDate: '2026-11-30');
      expect(reconciliation.unlock(transactions.listByAccount(pea).first.id).ok, isTrue);

      final refused = service.save(accountId: pea, month: '2026-10', amounts: [amount(world, 510000)]);

      expect(refused.code, OpErrorCode.notAllowed);
      expect(balanceOn('2026-11-30'), 765000);
    });

    test('a reconciled adjustment is not changed until it is unlocked', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);
      final reconciliation = ReconciliationService(store, log)
        ..reconcile(accountId: pea, statementBalanceCents: 765000, statementDate: '2026-11-30');

      final refused = service.save(accountId: pea, month: '2026-10', amounts: [amount(world, 510000)]);
      expect(refused.code, OpErrorCode.notAllowed);
      expect(amountIn('2026-10', 'ETF World'), 500000);
      expect(service.delete(europe).code, OpErrorCode.notAllowed);
      expect(service.save(accountId: pea, month: '2026-12', amounts: [amount(world, 600000)]).ok, isTrue);

      for (final row in transactions.listByAccount(pea)) {
        reconciliation.unlock(row.id);
      }
      final saved = service.save(accountId: pea, month: '2026-10', amounts: [amount(world, 510000)]);
      expect(saved.ok, isTrue);
      expect(saved.warning, isNotNull);
    });
  });

  group('selling', () {
    test('everything moves the amount received to a new cash holding', () {
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      final sold = service.sell(investmentId: europe, month: '2026-12', receivedCents: 200000).data!;

      expect(sold.adjustmentCents, 5000);
      expect(amountIn('2026-12', 'ETF Europe'), 0);
      expect(amountIn('2026-12', InvestmentStrings.cashName), 200000);
      expect(amountIn('2026-11', 'ETF Europe'), 195000);
      expect(balanceOn('2026-11-30'), 765000);
      expect(balanceOn('2026-12-31'), 770000);
    });

    test('a part is taken off the holding and added to the cash already there', () {
      final cash = addHolding('My cash', assetClass: 'cash');
      saveAll('2026-12', worldCents: 600000, europeCents: 200000);
      service.save(accountId: pea, month: '2026-12', amounts: [amount(cash, 10000)]);

      final sold = service.sell(investmentId: world, month: '2026-12', receivedCents: 150000, sellAll: false).data!;

      expect(sold.adjustmentCents, 0);
      expect(amountIn('2026-12', 'ETF World'), 450000);
      expect(amountIn('2026-12', 'My cash'), 160000);
      expect(service.list(pea), hasLength(3));
    });

    test('is refused in a past month when a later month is entered', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      final refused = service.sell(investmentId: europe, month: '2026-10', receivedCents: 190000);

      expect(refused.message, InvestmentStrings.sellLaterAmounts);
      expect(balanceOn('2026-11-30'), 765000);
      expect(service.list(pea), hasLength(2));
    });

    test('is refused in a past month when the cash has a later amount', () {
      final cash = addHolding('My cash', assetClass: 'cash');
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      service.save(accountId: pea, month: '2026-11', amounts: [amount(cash, 10000)]);

      final refused = service.sell(investmentId: europe, month: '2026-10', receivedCents: 190000);

      expect(refused.message, InvestmentStrings.sellLaterAmounts);
    });

    test('does not reuse the name of a holding that is not cash', () {
      addHolding(InvestmentStrings.cashName);
      saveAll('2026-12', worldCents: 600000, europeCents: 200000);

      service.sell(investmentId: europe, month: '2026-12', receivedCents: 200000);

      expect(amountIn('2026-12', InvestmentStrings.cashNameOf('PEA')), 200000);
    });

    test('is refused when it is not possible', () {
      final cash = addHolding('My cash', assetClass: 'cash');
      saveAll('2026-12', worldCents: 600000, europeCents: 0);
      OpErrorCode? sell(String id, int cents, {bool sellAll = true, String month = '2026-12'}) =>
          service.sell(investmentId: id, month: month, receivedCents: cents, sellAll: sellAll).code;

      expect(sell(world, 0), OpErrorCode.invalidValue);
      expect(sell(world, 600000, sellAll: false), OpErrorCode.invalidValue);
      expect(sell(world, 1, month: '2027-01'), OpErrorCode.invalidValue);
      expect(sell(europe, 100), OpErrorCode.invalidValue);
      expect(sell(cash, 100), OpErrorCode.notAllowed);
      store.accounts.save(store.accounts.getById(pea)!.copyWith(accountType: AccountType.assuranceVie));
      expect(sell(world, 100), OpErrorCode.notAllowed);
      expect(amountIn('2026-12', 'ETF World'), 600000);
    });

    test('hides the sold holding from the next month and keeps the cash', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 200000);
      service.sell(investmentId: europe, month: '2026-11', receivedCents: 200000);
      final cash = service.list(pea).firstWhere((holding) => holding.assetClass == AssetClass.cash);
      service.save(accountId: pea, month: '2026-11', amounts: [amount(cash.id, 0), amount(world, 700000)]);

      expect(shownIn('2026-11'), containsAll(['ETF Europe', cash.name, 'ETF World']));
      expect(shownIn('2026-12'), unorderedEquals([cash.name, 'ETF World']));
      expect(shownIn('2026-12', includeSold: true), contains('ETF Europe'));

      expect(service.save(accountId: pea, month: '2026-12', amounts: [amount(europe, 5000)]).ok, isTrue);
      expect(shownIn('2026-12'), contains('ETF Europe'));
    });
  });

  test('the holdings of a deleted account cannot be changed', () {
    saveAll('2026-12', worldCents: 500000, europeCents: 200000);
    expect(accounts.delete(pea).ok, isTrue);

    expect(service.update(world, name: 'New').code, OpErrorCode.notFound);
    expect(service.sell(investmentId: world, month: '2026-12', receivedCents: 100).code, OpErrorCode.notFound);
    expect(service.delete(world).code, OpErrorCode.notFound);
  });

  group('deleting', () {
    test('removes the past amounts and updates the balances', () {
      saveAll('2026-10', worldCents: 500000, europeCents: 190000);
      saveAll('2026-11', worldCents: 570000, europeCents: 195000);

      expect(service.delete(europe).ok, isTrue);
      expect(store.investmentAmounts.query('deleted = 0 AND investment_id = ?', [europe]), isEmpty);

      expect(service.list(pea).single.name, 'ETF World');
      expect(balanceOn('2026-10-31'), 500000);
      expect(balanceOn('2026-11-30'), 570000);
    });

    test('the only holding with amounts gives back the balance from before', () {
      service.save(accountId: pea, month: '2026-11', amounts: [amount(world, 570000)]);

      final deleted = service.delete(world);

      expect(deleted.ok, isTrue);
      expect(balanceOn('2026-12-31'), 700000);
      expect(transactions.listByAccount(pea), isEmpty);
    });
  });
}
