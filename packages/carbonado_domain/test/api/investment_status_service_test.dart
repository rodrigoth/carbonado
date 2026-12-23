import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/domain_strings_fr.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Investment status service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AccountService accounts;
  late CategoryService categories;
  late TransactionService transactions;
  late InvestmentService investments;
  late InvestmentStatusService service;
  late DateTime now;

  String addChecking({String startDate = '2026-01-01'}) =>
      accounts.create(name: 'Checking', startDate: startDate, initialBalanceCents: 10000000).data!.id;

  String addLivret(int cents, {String type = 'livret'}) => accounts
      .create(
        name: 'Account $type',
        startDate: '2026-01-01',
        onBudget: false,
        initialBalanceCents: cents,
        accountType: type,
      )
      .data!
      .id;

  String addCategory(String type) => categories.create(name: type, type: type).data!.id;

  void spend(String accountId, String categoryId, int cents, List<String> months) {
    for (final month in months) {
      expect(
        transactions.create(accountId: accountId, amountCents: -cents, date: '$month-10', categoryId: categoryId).ok,
        isTrue,
      );
    }
  }

  setUp(() {
    now = DateTime(2026, 12, 23);
    store = LocalStore.inMemory();
    accounts = AccountService(store, log);
    categories = CategoryService(store, log);
    transactions = TransactionService(store, log);
    investments = InvestmentService(store, log, now: () => now);
    service = InvestmentStatusService(store, investments);
  });

  tearDown(() => store.close());

  group('safety cushion', () {
    const lastSix = ['2026-06', '2026-07', '2026-08', '2026-09', '2026-10', '2026-11'];

    test('divides the livrets by the average expenses and debt payments', () {
      final checking = addChecking();
      addLivret(600000);
      spend(checking, addCategory('expense'), 150000, lastSix);
      expect(service.safetyCushion()!.coveredMonthTenths, 40);

      spend(checking, addCategory('debt'), 90000, lastSix);

      final cushion = service.safetyCushion()!;
      expect(cushion.savingsCents, 600000);
      expect(cushion.coveredMonthTenths, 25);
      expect(cushion.basedOnMonths, 6);
    });

    test('does not count income, saving, the current month or older months', () {
      final checking = addChecking();
      final livret = addLivret(600000);
      final expense = addCategory('expense');
      spend(checking, expense, 150000, lastSix);
      spend(checking, expense, 900000, ['2026-05', '2026-12']);
      spend(checking, addCategory('saving'), 50000, lastSix);
      spend(checking, addCategory('income'), -300000, lastSix);
      expect(service.safetyCushion()!.coveredMonthTenths, 40);

      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: livret,
        amountCents: 150000,
        date: '2026-11-15',
      );

      expect(service.safetyCushion()!.coveredMonthTenths, 50);
    });

    test('counts only the accounts of type livret', () {
      final checking = addChecking();
      addLivret(600000);
      addLivret(200000, type: 'pea');
      spend(checking, addCategory('expense'), 150000, lastSix);

      expect(service.safetyCushion()!.savingsCents, 600000);
    });

    test('a refund lowers the expenses', () {
      final checking = addChecking();
      addLivret(600000);
      final expense = addCategory('expense');
      spend(checking, expense, 200000, lastSix);
      spend(checking, expense, -50000, lastSix);

      expect(service.safetyCushion()!.coveredMonthTenths, 40);
    });

    test('uses the full months available', () {
      final checking = addChecking(startDate: '2026-08-15');
      addLivret(600000);
      final expense = addCategory('expense');
      spend(checking, expense, 10000, ['2026-08']);
      spend(checking, expense, 150000, ['2026-09', '2026-11']);

      final cushion = service.safetyCushion()!;

      expect(cushion.basedOnMonths, 2);
      expect(cushion.coveredMonthTenths, 40);
    });

    test('is not available without a full month or without a livret', () {
      final checking = addChecking(startDate: '2026-11-15');
      final expense = addCategory('expense');
      final livret = addLivret(600000);
      spend(checking, expense, 150000, ['2026-11', '2026-12']);
      expect(service.safetyCushion(), isNull);

      now = DateTime(2027, 1, 2);
      final cushion = service.safetyCushion()!;
      expect(cushion.basedOnMonths, 1);
      expect(cushion.coveredMonthTenths, 40);

      accounts.update(livret, accountType: 'other');
      expect(service.safetyCushion(), isNull);
    });

    test('uses only the months when every current account was there', () {
      final wallet = accounts.create(name: 'Wallet', startDate: '2026-01-01').data!.id;
      final checking = addChecking(startDate: '2026-10-01');
      addLivret(600000);
      final expense = addCategory('expense');
      spend(wallet, expense, 5000, lastSix);
      spend(checking, expense, 195000, ['2026-10', '2026-11']);
      accounts.create(name: 'Next year', startDate: '2027-02-01');

      final cushion = service.safetyCushion()!;

      expect(cushion.basedOnMonths, 2);
      expect(cushion.coveredMonthTenths, 30);
    });

    test('skips a first month cut by the closing day', () {
      final card = accounts.create(name: 'Card', startDate: '2026-10-01', closingDay: 5).data!.id;
      addLivret(600000);
      final expense = addCategory('expense');
      transactions
        ..create(accountId: card, amountCents: -20000, date: '2026-10-03', categoryId: expense)
        ..create(accountId: card, amountCents: -150000, date: '2026-10-20', categoryId: expense);

      final cushion = service.safetyCushion()!;

      expect(cushion.basedOnMonths, 1);
      expect(cushion.coveredMonthTenths, 40);
    });

    test('counts only the money that is on the livrets today', () {
      final checking = addChecking();
      final livret = addLivret(600000);
      spend(checking, addCategory('expense'), 150000, lastSix);
      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: livret,
        amountCents: 300000,
        date: '2027-02-01',
      );
      accounts.create(
        name: 'Next livret',
        startDate: '2027-03-01',
        onBudget: false,
        initialBalanceCents: 900000,
        accountType: 'livret',
      );

      expect(service.safetyCushion()!.savingsCents, 600000);
    });

    test('a transfer with a livret does not change the expenses, whatever its category', () {
      final checking = addChecking();
      final livret = addLivret(1500000);
      final expense = addCategory('expense');
      spend(checking, expense, 150000, lastSix);
      spend(checking, expense, 600000, ['2026-11']);
      transactions
        ..createTransfer(
          fromAccountId: livret,
          toAccountId: checking,
          amountCents: 600000,
          date: '2026-11-12',
          categoryId: expense,
        )
        ..createTransfer(
          fromAccountId: checking,
          toAccountId: livret,
          amountCents: 100000,
          date: '2026-10-12',
          categoryId: expense,
        );

      expect(service.safetyCushion()!.coveredMonthTenths, 40);
    });

    test('a payment to a loan account with a debt category counts', () {
      final checking = addChecking();
      addLivret(600000);
      final loan = addLivret(0, type: 'other');
      transactions.createTransfer(
        fromAccountId: checking,
        toAccountId: loan,
        amountCents: 100000,
        date: '2026-11-05',
        categoryId: addCategory('debt'),
      );

      expect(service.safetyCushion()!.coveredMonthTenths, 60);
    });

    test('skips a month with only a refund and rounds down', () {
      final checking = addChecking();
      addLivret(599999);
      final expense = addCategory('expense');
      spend(checking, expense, 150000, ['2026-10']);
      spend(checking, expense, -20000, ['2026-11']);

      final cushion = service.safetyCushion()!;

      expect(cushion.basedOnMonths, 1);
      expect(cushion.coveredMonthTenths, 39);
    });

    test('is zero when the livrets are below zero', () {
      final checking = addChecking();
      addLivret(-50000);
      spend(checking, addCategory('expense'), 150000, lastSix);

      expect(service.safetyCushion()!.coveredMonthTenths, 0);
    });

    test('counts a livret that is in the budget', () {
      final checking = addChecking();
      accounts.create(name: 'Livret A', startDate: '2026-01-01', initialBalanceCents: 300000, accountType: 'livret');
      spend(checking, addCategory('expense'), 150000, lastSix);

      expect(service.safetyCushion()!.coveredMonthTenths, 20);
    });
  });

  group('monthly reminder', () {
    String addHolding(String accountId, String name) =>
        investments.create(accountId: accountId, name: name, assetClass: 'equities').data!.id;

    void save(String accountId, String month, String holdingId, int cents) => expect(
      investments
          .save(
            accountId: accountId,
            month: month,
            amounts: [InvestmentAmountInput(investmentId: holdingId, amountCents: cents)],
          )
          .ok,
      isTrue,
    );

    List<int> counts() {
      final reminder = service.monthlyReminder();
      return [reminder.updatedCount, reminder.accountCount];
    }

    test('counts the accounts with amounts for the month', () {
      addChecking();
      addLivret(100000);
      expect(counts(), [0, 0]);

      final pea = addLivret(0, type: 'pea');
      final world = addHolding(pea, 'ETF World');
      final europe = addHolding(pea, 'ETF Europe');
      final cto = addLivret(0, type: 'cto');
      addHolding(cto, 'ETF US');
      save(pea, '2026-11', world, 100000);
      expect(counts(), [0, 2]);

      save(pea, '2026-12', world, 110000);
      expect(counts(), [1, 2]);

      save(pea, '2026-12', europe, 50000);
      expect(counts(), [1, 2]);
      expect(service.monthlyReminder().month.toString(), '2026-12');
    });

    test('leaves out a PEA with only empty cash', () {
      final pea = addLivret(0, type: 'pea');
      final cash = investments.create(accountId: pea, name: 'Cash', assetClass: 'cash').data!.id;
      save(pea, '2026-11', cash, 0);

      expect(counts(), [0, 0]);
    });

    test('the French sentences use the singular and the plural', () {
      const strings = DomainStringsFr();

      expect(strings.investmentMonthlyReminder('2026-12', 1, 6), contains('1 compte mis à jour sur 6'));
      expect(strings.investmentMonthlyReminder('2026-12', 4, 6), contains('4 comptes mis à jour sur 6'));
      expect(strings.investmentSafetyCushion(2, 5), contains('2,5 mois'));
    });

    test('leaves out an account whose holdings were sold in an earlier month', () {
      final account = addLivret(0, type: 'assuranceVie');
      final fund = addHolding(account, 'Fund');
      save(account, '2026-10', fund, 100000);
      save(account, '2026-11', fund, 0);
      expect(counts(), [0, 0]);

      save(account, '2026-12', fund, 0);
      expect(counts(), [1, 1]);
    });
  });
}
