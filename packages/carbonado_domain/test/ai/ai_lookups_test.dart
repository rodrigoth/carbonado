import 'dart:convert';

import 'package:test/test.dart';
import 'package:carbonado_domain/ai/ai_lookups.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/ai/ai_tool_call.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// AI lookups test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AiSettingsService settings;
  late AiLookups lookups;
  late TransactionService transactions;
  late String visaId;
  late String savingsId;
  late String foodId;

  setUp(() {
    store = LocalStore.inMemory();
    settings = AiSettingsService(store, AiModelService(store, log), log);
    lookups = AiLookups(store, settings, log);
    transactions = TransactionService(store, log);
    final accounts = AccountService(store, log);
    visaId = accounts
        .create(name: 'Visa', startDate: '2026-01-01', initialBalanceCents: 10000, note: 'secret note')
        .data!
        .id;
    savingsId = accounts.create(name: 'Savings', startDate: '2026-01-01', onBudget: false).data!.id;
    foodId = CategoryService(store, log).create(name: 'Food', type: 'expense', note: 'secret note').data!.id;
    PlanService(store, log).setPlanned(categoryId: foodId, month: '2026-03', amountCents: 5000);
    transactions
      ..create(
        accountId: visaId,
        categoryId: foodId,
        amountCents: -1250,
        date: '2026-03-05',
        payee: 'Market',
        notes: 'secret note',
      )
      ..create(accountId: visaId, categoryId: foodId, amountCents: -300, date: '2026-04-02', payee: 'Cafe')
      ..createTransfer(fromAccountId: visaId, toAccountId: savingsId, amountCents: 2000, date: '2026-03-10');
  });

  tearDown(() => store.close());

  String run(String name, [Map<String, Object> arguments = const {}]) =>
      lookups.run(AiToolCall(id: 'call', name: name, arguments: jsonEncode(arguments)));

  Map<String, dynamic> read(String name, [Map<String, Object> arguments = const {}]) =>
      jsonDecode(run(name, arguments)) as Map<String, dynamic>;

  List<Object?> valuesOf(Map<String, dynamic> result, String list, String field) => [
    for (final item in result[list] as List<dynamic>) (item as Map<String, dynamic>)[field],
  ];

  test('month_summary gives the planned and actual amounts', () {
    final result = read('month_summary', {'month': '2026-03'});

    expect(
      result['categories'],
      contains(equals({'name': 'Food', 'type': 'expense', 'planned': 50, 'actual': 12.5})),
    );
    expect((result['totals'] as Map<String, dynamic>)['expense'], {'planned': 50, 'actual': 12.5});
  });

  test('month_summary gives the carry-over, the starting balances, the adjustments and the leftover', () {
    transactions.create(
      accountId: visaId,
      categoryId: Category.systemEnvelopeId,
      amountCents: 500,
      date: '2026-03-20',
    );
    List<Object?> balancesOf(String month) {
      final summary = read('month_summary', {'month': month});
      return [
        for (final field in ['carry_in', 'starting_balances', 'adjustments', 'leftover']) summary[field],
      ];
    }

    expect(balancesOf('2026-01'), [0, 100, 0, 100]);
    expect(balancesOf('2026-03'), [100, 0, 5, 72.5]);
  });

  test('year_overview gives twelve amounts per category', () {
    final result = read('year_overview', {'year': 2026});

    final food = (result['categories'] as List<dynamic>).cast<Map<String, dynamic>>().singleWhere(
      (line) => line['name'] == 'Food',
    );
    expect(food['actual'], [0, 0, 12.5, 3, 0, 0, 0, 0, 0, 0, 0, 0]);
  });

  test('accounts gives the balances', () {
    expect(
      read('accounts')['accounts'],
      unorderedEquals([
        {'name': 'Visa', 'balance': 64.5, 'on_budget': true},
        {'name': 'Savings', 'balance': 20, 'on_budget': false},
      ]),
    );
  });

  test('net_worth gives the month ends of the year', () {
    final result = read('net_worth', {'year': '2026'});

    expect(valuesOf(result, 'months', 'total'), [100, 100, 87.5, ...List.filled(9, 84.5)]);
  });

  group('transactions', () {
    test('lists the newest first', () {
      expect(valuesOf(read('transactions'), 'transactions', 'date').first, '2026-04-02');
    });

    test('filters by dates, category, account and payee', () {
      expect(read('transactions', {'from': '2026-03-05', 'to': '2026-03-09'})['total'], -12.5);
      expect(read('transactions', {'from': '2026-03-05', 'to': '2026-03-05'})['count'], 1);
      expect(read('transactions', {'category': 'food'})['count'], 2);
      expect(read('transactions', {'account': 'Savings'})['total'], 20);
      expect(valuesOf(read('transactions', {'payee': 'mark'}), 'transactions', 'payee'), ['Market']);
    });

    test('filters by the budget month, which can differ from the date', () {
      final cardId = AccountService(store, log).create(name: 'Card', startDate: '2026-01-01', closingDay: 25).data!.id;
      transactions.create(
        accountId: cardId,
        categoryId: foodId,
        amountCents: -5000,
        date: '2026-03-28',
        payee: 'Late market',
      );

      final april = read('transactions', {'month': '2026-04', 'category': 'Food'});

      expect(valuesOf(april, 'transactions', 'payee'), ['Cafe', 'Late market']);
      expect(valuesOf(april, 'transactions', 'budget_month'), ['2026-04', '2026-04']);
      final summary = (read('month_summary', {'month': '2026-04'})['totals'] as Map<String, dynamic>)['expense'];
      expect((summary as Map<String, dynamic>)['actual'], -(april['total'] as num));
    });

    test('names the other account of a transfer', () {
      final result = read('transactions', {'account': 'Savings'});

      expect(valuesOf(result, 'transactions', 'transfer_account'), ['Visa']);
    });

    test('shows the chosen number and counts every match', () {
      settings.setLimit('transactions', '10');
      for (var index = 0; index < 10; index++) {
        transactions.create(
          accountId: visaId,
          categoryId: foodId,
          amountCents: -100,
          date: '2026-05-01',
          payee: 'Bakery',
        );
      }

      final result = read('transactions', {'category': 'Food'});

      expect(result['count'], 12);
      expect(result['shown'], 10);
      expect(result['total'], -25.5);
      expect(result['transactions'], hasLength(10));
    });

    test('refuses an unknown name and a bad date', () {
      for (final arguments in [
        {'category': 'Other'},
        {'account': 'Other'},
        {'from': 'March'},
        {'month': 'March'},
      ]) {
        expect(read('transactions', arguments).keys, ['error']);
      }
    });
  });

  test('never gives the notes or the internal IDs', () {
    final all = [
      run('month_summary', {'month': '2026-03'}),
      run('year_overview', {'year': '2026'}),
      run('accounts'),
      run('net_worth', {'year': '2026'}),
      run('transactions'),
    ].join();

    for (final hidden in ['secret note', visaId, savingsId, foodId, for (final item in transactions.list()) item.id]) {
      expect(all, isNot(contains(hidden)));
    }
  });

  test('returns an error for an unknown function, bad arguments and a missing month', () {
    expect(read('delete_everything').keys, ['error']);
    expect(read('month_summary').keys, ['error']);
    expect(
      jsonDecode(lookups.run(const AiToolCall(id: 'call', name: 'transactions', arguments: '{"payee"'))),
      contains('error'),
    );
  });
}
