import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/investment/deposit_status.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Deposit limit service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late TransactionService transactions;
  late InvestmentService investments;
  late DepositLimitService service;
  late DateTime now;
  late String checking;

  String add(String name, String type, {String? owner, int? priorCents, String? openingDate, int balanceCents = 0}) =>
      accounts
          .create(
            name: name,
            startDate: '2026-01-01',
            onBudget: false,
            accountType: type,
            owner: owner,
            priorDepositsCents: priorCents,
            openingDate: openingDate,
            initialBalanceCents: balanceCents,
          )
          .data!
          .id;

  void transfer(String from, String to, int cents, {String date = '2026-10-15'}) => expect(
    transactions.createTransfer(fromAccountId: from, toAccountId: to, amountCents: cents, date: date).ok,
    isTrue,
  );

  DepositStatus statusOf(String id) => service.list().firstWhere((status) => status.account.id == id);

  setUp(() {
    now = DateTime(2026, 12, 23);
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    transactions = TransactionService(store, log);
    investments = InvestmentService(store, log, now: () => now);
    service = DepositLimitService(store, investments);
    checking = accounts.create(name: 'Checking', startDate: '2026-01-01').data!.id;
  });

  tearDown(() => store.close());

  group('deposits', () {
    test('are the earlier deposits and the transfers to the account', () {
      final pea = add('PEA', 'pea', priorCents: 4000000);
      transfer(checking, pea, 230000);

      final status = statusOf(pea);

      expect([status.depositsCents, status.limitCents, status.remainingCents], [4230000, 15000000, 10770000]);
      expect([status.isCombinedLimit, status.needsOwner], [false, false]);
    });

    test('do not count adjustments, withdrawals, dividends or later transfers', () {
      final pea = add('PEA', 'pea');
      transfer(checking, pea, 100000);
      transfer(pea, checking, 40000);
      transactions.create(accountId: pea, amountCents: 500, date: '2026-10-20');
      transfer(checking, pea, 70000, date: '2027-02-01');
      final fund = investments.create(accountId: pea, name: 'ETF', assetClass: 'equities').data!.id;
      investments.save(
        accountId: pea,
        month: '2026-12',
        amounts: [InvestmentAmountInput(investmentId: fund, amountCents: 900000)],
      );
      expect(statusOf(pea).depositsCents, 100000);

      now = DateTime(2027, 2, 1);
      expect(statusOf(pea).depositsCents, 170000);
    });

    test('count once when the money moves between two PEA of the same owner', () {
      final old = add('Old PEA', 'pea', owner: 'Ana', priorCents: 1000000, balanceCents: 1000000);
      final current = add('New PEA', 'pea', owner: 'Ana');
      transfer(old, current, 1000000);

      expect(statusOf(current).depositsCents, 0);
      expect(statusOf(current).remainingCents, 14000000);
      expect(statusOf(old).remainingCents, 14000000);
    });

    test('count again when the money moves from a PEA to a PEA-PME', () {
      final pea = add('PEA', 'pea', owner: 'Ana', priorCents: 15000000, balanceCents: 15000000);
      final pme = add('PEA-PME', 'peaPme', owner: 'Ana');
      transfer(pea, pme, 5000000);

      final status = statusOf(pme);

      expect([status.depositsCents, status.countedCents, status.remainingCents], [5000000, 20000000, 2500000]);
    });

    test('count from the start date and not after a delete', () {
      final pea = add('PEA', 'pea');
      transfer(checking, pea, 1000, date: '2025-12-31');
      expect(statusOf(pea).depositsCents, 0);

      transfer(checking, pea, 2000, date: '2026-01-01');
      expect(statusOf(pea).depositsCents, 2000);

      final deposit = store.transactions.getAll().firstWhere((row) => row.accountId == pea && row.amountCents == 2000);
      expect(transactions.delete(deposit.id).ok, isTrue);
      expect(statusOf(pea).depositsCents, 0);
    });

    test('ask for the earlier deposits until they are entered', () {
      final pea = add('PEA', 'pea');
      expect(statusOf(pea).needsPriorDeposits, isTrue);

      accounts.update(pea, priorDepositsCents: 0);
      expect(statusOf(pea).needsPriorDeposits, isFalse);
    });

    test('are listed only for the PEA and the PEA-PME', () {
      add('CTO', 'cto');
      final pme = add('PEA-PME', 'peaPme');

      expect(service.list().single.account.id, pme);
      expect(statusOf(pme).limitCents, 22500000);
    });
  });

  group('limits', () {
    test('the PEA and the PEA-PME of one owner share a limit', () {
      final pea = add('PEA', 'pea', owner: 'Ana', priorCents: 12000000);
      final pme = add('PEA-PME', 'peaPme', owner: ' ana ', priorCents: 9000000);

      for (final id in [pea, pme]) {
        final status = statusOf(id);
        expect([status.limitCents, status.remainingCents, status.isCombinedLimit], [22500000, 1500000, true]);
      }
    });

    test('the limit of the PEA applies when it is reached first', () {
      final pea = add('PEA', 'pea', owner: 'Ana', priorCents: 14000000);
      final pme = add('PEA-PME', 'peaPme', owner: 'Ana', priorCents: 1000000);

      expect([statusOf(pea).remainingCents, statusOf(pea).isCombinedLimit], [1000000, false]);
      expect([statusOf(pme).remainingCents, statusOf(pme).isCombinedLimit], [7500000, true]);
    });

    test('are separate for two owners and for accounts without an owner', () {
      final ana = add('PEA Ana', 'pea', owner: 'Ana', priorCents: 14000000);
      final leo = add('PEA-PME Leo', 'peaPme', owner: 'Leo', priorCents: 14000000);
      final first = add('PEA 1', 'pea', priorCents: 14000000);
      final second = add('PEA-PME 2', 'peaPme', priorCents: 14000000);

      expect(
        [
          for (final id in [ana, leo, first, second]) statusOf(id).remainingCents,
        ],
        [1000000, 8500000, 1000000, 8500000],
      );
      expect(
        [
          for (final id in [ana, leo, first, second]) statusOf(id).needsOwner,
        ],
        [false, false, true, true],
      );
    });

    test('can be passed', () {
      final pea = add('PEA', 'pea', priorCents: 14900000);
      transfer(checking, pea, 300000);

      expect(statusOf(pea).remainingCents, -200000);
    });
  });

  group('five years', () {
    test('start at the opening date', () {
      final pea = add('PEA', 'pea', openingDate: '2022-03-15');
      final status = statusOf(pea);
      expect(DayDate.format(status.fiveYearDate!), '2027-03-15');
      expect(status.monthsToFiveYears, 3);

      now = DateTime(2027, 3, 14);
      expect(statusOf(pea).monthsToFiveYears, 1);
      now = DateTime(2027, 3, 15);
      expect(statusOf(pea).monthsToFiveYears, 0);
      now = DateTime(2028, 1, 1);
      expect(statusOf(pea).monthsToFiveYears, 0);
    });

    test('end on 1 March for an account opened on 29 February', () {
      final pea = add('PEA', 'pea', openingDate: '2024-02-29');

      expect(DayDate.format(statusOf(pea).fiveYearDate!), '2029-03-01');
    });

    test('are unknown without an opening date', () {
      expect(statusOf(add('PEA', 'pea')).fiveYearDate, isNull);
    });
  });

  test('the account fields are checked and changed', () {
    final pea = add('PEA', 'pea', openingDate: '2022-03-15', priorCents: 100);

    expect(accounts.update(pea, openingDate: '2022-13-01').message, DateStrings.invalidDate('2022-13-01'));
    expect(accounts.update(pea, priorDepositsCents: -1).message, AccountStrings.priorDepositsNegative);
    expect(accounts.update(pea, openingDate: 'x').code, OpErrorCode.invalidValue);
    expect(accounts.update(pea, name: 'Main').data!.priorDepositsCents, 100);

    final changed = accounts.update(pea, openingDate: '2021-01-31', priorDepositsCents: 0).data!;
    expect([DayDate.format(changed.openingDate!), changed.priorDepositsCents], ['2021-01-31', 0]);
  });
}
