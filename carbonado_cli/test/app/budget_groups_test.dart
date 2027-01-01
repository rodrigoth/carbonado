import 'package:test/test.dart';
import 'package:carbonado_cli/app/budget/budget_groups.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

final class _Access implements CommandAccess {
  @override
  bool hasOption(String optionId) => true;

  @override
  bool get hasOpenConfig => true;
}

final class _Yes implements CommandConfirmation {
  @override
  Future<bool> confirm(CommandDescriptor command) async => true;
}

final class _Unused implements CommandProgress, CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late LocalStore store;
  late CommandRunner runner;

  setUp(() {
    store = LocalStore.inMemory();
    const log = NullLogService();
    final unused = _Unused();
    runner = CommandRunner(
      registry: CommandRegistry.build(core: buildBudgetGroups(store: store, log: log)),
      access: _Access(),
      context: CommandContext(progress: unused, files: unused),
      log: log,
    );
  });

  tearDown(() => store.close());

  Future<CommandRunResult> run(String line) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Yes());
  }

  Future<String> message(String line) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.ok, reason: result.message);
    return (result.output! as MessageOutput).text;
  }

  Future<List<List<String>>> rows(String line) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.ok, reason: result.message);
    return [for (final row in (result.output! as TableOutput).rows) row.cells];
  }

  Future<Map<String, String>> fields(String line) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.ok, reason: result.message);
    return {for (final field in (result.output! as FieldsOutput).fields) field.label: field.value};
  }

  Future<void> expectFailure(String line, CommandRunStatus status, String expectedMessage) async {
    final result = await run(line);
    expect(result.status, status);
    expect(result.message, expectedMessage);
  }

  Future<void> createSampleSetup() async {
    await message('/accounts/create Checking 2026-10-01 1000');
    await message('/accounts/create Visa 2026-10-01 --closing-day 23');
    await message('/accounts/create Savings 2026-10-01 500 false');
    await message('/categories/create Salary income');
    await message('/categories/create Groceries expense true');
    await message('/categories/create Emergency saving');
  }

  Transaction onlyTransaction() => store.transactions.getAll().single;

  // ---------------------------------------------------------------------------
  // Accounts
  // ---------------------------------------------------------------------------

  group('accounts', () {
    test('create and list show the account values', () async {
      expect(await message('/accounts/create Checking 2026-10-01 1200,5'), CliStrings.accountCreated('Checking'));
      await message('/accounts/create Savings 2026-10-01 --on-budget false');
      await message('/accounts/create Visa 2026-10-01 --closing-day 23');

      expect(await rows('/accounts/list'), [
        ['Checking', CliStrings.onBudgetLabel, '€1,200.50', '€1,200.50', '2026-10-01', '', '0', '', '', '0', '', '', ''],
        ['Savings', CliStrings.offBudgetLabel, '€0.00', '€0.00', '2026-10-01', '', '0', '', '', '0', '', '', ''],
        ['Visa', CliStrings.onBudgetLabel, '€0.00', '€0.00', '2026-10-01', '', '0', '', '', '0', '23', '', ''],
      ]);
    });

    test('list shows the last imported date only from imported transactions', () async {
      await message('/accounts/create Checking 2026-10-01');
      await message('/accounts/create Savings 2026-10-01');
      final checking = store.accounts.getAll().firstWhere((account) => account.name == 'Checking');
      store.transactions.save(
        Transaction(
          id: 'imported',
          accountId: checking.id,
          amountCents: -1000,
          dateOccurred: DateTime.utc(2026, 10, 15).millisecondsSinceEpoch,
          budgetMonth: 10,
          budgetYear: 2026,
          importFingerprint: 'fp-1',
        ),
      );
      store.transactions.save(
        Transaction(
          id: 'manual',
          accountId: checking.id,
          amountCents: -500,
          dateOccurred: DateTime.utc(2026, 10, 20).millisecondsSinceEpoch,
          budgetMonth: 10,
          budgetYear: 2026,
        ),
      );

      expect(await rows('/accounts/list'), [
        ['Checking', CliStrings.onBudgetLabel, '€0.00', '-€15.00', '2026-10-01', '', '2', '2026-10-20', '2026-10-15', '2', '', '', ''],
        ['Savings', CliStrings.onBudgetLabel, '€0.00', '€0.00', '2026-10-01', '', '0', '', '', '0', '', '', ''],
      ]);
    });

    test('create rejects an amount with more than two decimals', () async {
      await expectFailure(
        '/accounts/create Checking 2026-10-01 12.505',
        CommandRunStatus.failed,
        MoneyStrings.invalidAmount('12.505'),
      );
    });

    test('create passes the domain error for a bad date', () async {
      await expectFailure(
        '/accounts/create Checking 2026-13-01',
        CommandRunStatus.failed,
        DateStrings.invalidDate('2026-13-01'),
      );
    });

    test('update changes the name and the initial balance', () async {
      await message('/accounts/create Checking 2026-10-01');

      expect(await message('/accounts/update Checking --name Main --balance 50'), CliStrings.accountUpdated('Main'));
      expect((await rows('/accounts/list')).single.take(3), ['Main', CliStrings.onBudgetLabel, '€50.00']);
    });

    test('create and update set show in budget', () async {
      await message('/accounts/create PEA 2026-10-01 --on-budget false --show-in-budget false');
      expect(store.accounts.getAll().single.showInBudget, isFalse);

      expect(await message('/accounts/update PEA --show-in-budget true'), CliStrings.accountUpdated('PEA'));
      expect(store.accounts.getAll().single.showInBudget, isTrue);
    });

    test('set-closing-day sets and clears the day', () async {
      await message('/accounts/create Visa 2026-10-01');

      await message('/accounts/set-closing-day Visa 23');
      expect(store.accounts.getAll().single.closingDay, 23);

      await message('/accounts/set-closing-day Visa');
      expect(store.accounts.getAll().single.closingDay, isNull);
    });

    test('set-classes, reconcile-classes and allocation', () async {
      await message('/accounts/create PEA 2026-10-01 10000 false');
      expect(await message('/accounts/set-classes PEA stocks:9500,cash:500'), CliStrings.accountUpdated('PEA'));
      expect((await rows('/accounts/list')).single[11], 'Stocks €9,500.00, Cash €500.00');

      await expectFailure(
        '/accounts/reconcile-classes PEA stocks:9900,cash:600 2026-10-31',
        CommandRunStatus.preconditionFailed,
        CliStrings.reconcileMismatch('€10,500.00', '€10,000.00', '€500.00'),
      );
      await message('/accounts/reconcile-classes PEA stocks:9900,cash:600 2026-10-31 --adjust true');
      expect(await rows('/accounts/allocation'), [
        ['Stocks', '€9,900.00', '94.3%'],
        ['Cash', '€600.00', '5.7%'],
      ]);

      await message('/accounts/set-classes PEA');
      expect(await rows('/accounts/allocation'), [
        [AssetStrings.unclassified, '€10,500.00', '100.0%'],
      ]);
    });

    test('an unknown account name is a usage error', () async {
      final result = await run('/accounts/update Nope --name X');

      expect(result.status, CommandRunStatus.usageError);
    });

    test('a duplicated name is refused instead of guessed', () async {
      store.accounts.save(const Account(id: 'cash_1', name: 'Cash', startDate: 0));
      store.accounts.save(const Account(id: 'cash_2', name: 'Cash', startDate: 0));

      await expectFailure(
        '/accounts/update Cash --name Wallet',
        CommandRunStatus.failed,
        CliStrings.accountAmbiguous('Cash'),
      );
    });

    test('an archived account is no longer a choice until it is restored', () async {
      await createSampleSetup();

      await expectFailure(
        '/accounts/archive Checking',
        CommandRunStatus.preconditionFailed,
        AccountStrings.archiveBalanceNotZero,
      );
      expect(await message('/accounts/archive Visa'), CliStrings.accountArchived('Visa'));
      expect({for (final row in await rows('/accounts/list')) row.first: row.last}, {
        'Checking': '',
        'Savings': '',
        'Visa': CliStrings.yesLabel,
      });
      for (final line in [
        '/transactions/create Visa -10 2026-11-05 Groceries',
        '/transactions/transfer Checking Visa 10 2026-11-05',
        '/accounts/reconcile Visa 0 2026-11-30',
        '/accounts/archive Visa',
      ]) {
        expect((await run(line)).status, CommandRunStatus.usageError, reason: line);
      }
      expect(await rows('/transactions/list Visa'), isEmpty);

      expect(await message('/accounts/restore Visa'), CliStrings.accountRestored('Visa'));
      await message('/transactions/create Visa -10 2026-11-05 Groceries');
    });

    test('an archived account does not hide an investment with the same name', () async {
      await message('/accounts/create Livret 2026-10-01');
      await message('/accounts/archive Livret');
      await message('/accounts/create Livret 2026-10-01 --on-budget false');

      await message('/transactions/create Livret 10 2026-11-05');
      expect(store.accounts.getById(onlyTransaction().accountId)!.archived, isFalse);

      expect(await message('/accounts/restore Livret'), CliStrings.accountRestored('Livret'));
      expect(store.accounts.getAll().map((account) => account.archived), everyElement(isFalse));
    });

    test('delete removes an unused account and keeps one with transactions', () async {
      await createSampleSetup();
      await message('/transactions/create Checking -10 2026-11-05 Groceries');

      expect(await message('/accounts/delete Savings'), CliStrings.accountDeleted('Savings'));
      await expectFailure('/accounts/delete Checking', CommandRunStatus.failed, AccountStrings.inUse);
      expect([for (final row in await rows('/accounts/list')) row.first], ['Checking', 'Visa']);
    });
  });

  group('net worth', () {
    setUp(() async {
      await createSampleSetup();
      await message('/transactions/transfer Checking Savings 200 2026-11-10 Emergency');
    });

    test('net-worth shows on budget, off budget and total', () async {
      expect(await fields('/accounts/net-worth'), {
        CliStrings.columnOnBudget: '€800.00',
        CliStrings.columnOffBudget: '€700.00',
        CliStrings.columnTotal: '€1,500.00',
      });
    });

    test('net-worth-year shows the balance at the end of each month', () async {
      final months = await rows('/accounts/net-worth-year 2026');

      expect(months, hasLength(12));
      expect(months.first, ['2026-01', '€0.00', '€0.00', '€0.00']);
      expect(months[9], ['2026-10', '€1,000.00', '€500.00', '€1,500.00']);
      expect(months[10], ['2026-11', '€800.00', '€700.00', '€1,500.00']);
    });

    test('performance shows the value, the money put in and the gain', () async {
      await message('/accounts/reconcile Savings 714 2026-11-30 --adjust true');

      expect(await fields('/accounts/performance Savings'), {
        CliStrings.columnValue: '€714.00',
        CliStrings.columnPutIn: '€700.00',
        CliStrings.columnGain: '€14.00',
        CliStrings.gainPercentLabel: '2.0%',
      });
      expect((await rows('/accounts/performance-months Savings')).take(2), [
        ['2026-10', '€0.00', '€0.00', '€500.00', '€500.00'],
        ['2026-11', '€200.00', '€14.00', '€700.00', '€714.00'],
      ]);
    });

    test('investment-gains shows the gain of each investment per month and in total', () async {
      await message('/accounts/reconcile Savings 714 2026-11-30 --adjust true');

      final months = await rows('/accounts/investment-gains 2026');
      expect(months, hasLength(13));
      expect(months.first, ['2026-01', '€0.00', '€0.00']);
      expect(months[10], ['2026-11', '€14.00', '€14.00']);
      expect(months.last, [CliStrings.columnTotal, '€14.00', '€14.00']);
      await expectFailure('/accounts/investment-gains 26', CommandRunStatus.failed, DateStrings.invalidYear('26'));
    });

    test('performance is only for investments', () async {
      expect((await run('/accounts/performance Checking')).status, CommandRunStatus.usageError);
      expect((await run('/accounts/performance-months Checking')).status, CommandRunStatus.usageError);
    });

    test('an invalid year passes the domain error', () async {
      await expectFailure('/accounts/net-worth-year 26', CommandRunStatus.failed, DateStrings.invalidYear('26'));
    });
  });

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------

  group('categories', () {
    test('create and list hide the System Envelope', () async {
      expect(
        await message('/categories/create Groceries expense true --note Market'),
        CliStrings.categoryCreated('Groceries'),
      );

      expect(await rows('/categories/list'), [
        ['Groceries', 'expense', CliStrings.yesLabel, '', 'Market', '0', '', '', '€0.00'],
      ]);
    });

    test('an unknown type is a usage error', () async {
      final result = await run('/categories/create Rent rent');

      expect(result.status, CommandRunStatus.usageError);
    });

    test('rename changes the name', () async {
      await message('/categories/create Food expense');

      expect(await message('/categories/rename Food Groceries'), CliStrings.categoryRenamed('Food', 'Groceries'));
      expect((await rows('/categories/list')).last.first, 'Groceries');
    });

    test('the System Envelope is not a category choice', () async {
      final result = await run('/categories/rename "System Envelope" Other');

      expect(result.status, CommandRunStatus.usageError);
    });

    test('an archived category is no longer a choice until it is restored', () async {
      await message('/categories/create Food expense');

      expect(await message('/categories/archive Food'), CliStrings.categoryArchived('Food'));
      expect((await rows('/categories/list')).single[3], CliStrings.yesLabel);
      expect((await run('/plans/set Food 2026-11 900')).status, CommandRunStatus.usageError);
      expect((await run('/categories/archive Food')).status, CommandRunStatus.usageError);

      expect(await message('/categories/restore Food'), CliStrings.categoryRestored('Food'));
      expect((await rows('/categories/list')).single[3], '');
      await message('/plans/set Food 2026-11 900');
    });

    test('a new category can reuse the name of an archived one', () async {
      await message('/categories/create Food expense');
      await message('/categories/archive Food');
      await message('/categories/create Food expense');

      await message('/plans/set Food 2026-11 900');

      expect(store.categories.getById(store.categoryPeriods.getAll().single.categoryId)!.archived, isFalse);

      await message('/categories/rename Food Meals');
      await message('/categories/rename Food Groceries');

      final archivedByName = {
        for (final category in store.categories.getAll())
          if (!category.isSystem) category.name: category.archived,
      };
      expect(archivedByName, {'Meals': false, 'Groceries': true});
    });

    test('delete removes an unused category and keeps a planned one', () async {
      await message('/categories/create Food expense');
      await message('/categories/create Rent expense');
      await message('/plans/set Rent 2026-11 900');

      expect(await message('/categories/delete Food'), CliStrings.categoryDeleted('Food'));
      await expectFailure('/categories/delete Rent', CommandRunStatus.failed, CategoryStrings.inUse);
    });
  });

  // ---------------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------------

  group('transactions', () {
    setUp(createSampleSetup);

    test('create returns the id and stores the amount in cents', () async {
      final text = await message('/transactions/create Checking -12,50 2026-11-05 Groceries --payee Market');

      final transaction = onlyTransaction();
      expect(text, CliStrings.transactionCreated(transaction.id));
      expect(transaction.amountCents, -1250);
      expect(transaction.payee, 'Market');
    });

    test('list shows the budget month from the closing day', () async {
      await message('/transactions/create Visa -45.30 2026-11-24 Groceries --payee Market');

      final transaction = onlyTransaction();
      expect(await rows('/transactions/list Visa'), [
        [transaction.id, '2026-11-24', '2026-12', 'Market', 'Groceries', '', '-€45.30', ''],
      ]);
    });

    test('--month overrides the budget month', () async {
      await message('/transactions/create Checking 2500 2026-10-25 Salary --month 2026-11');

      expect(onlyTransaction().budgetMonth, 11);
    });

    test('an off-budget transaction cannot have a category', () async {
      await expectFailure(
        '/transactions/create Savings 10 2026-11-05 Groceries',
        CommandRunStatus.failed,
        TransactionStrings.categoryNotAllowed,
      );
    });

    test('an on-budget transaction needs a category', () async {
      await expectFailure(
        '/transactions/create Checking -10 2026-11-05',
        CommandRunStatus.failed,
        TransactionStrings.categoryRequired,
      );
    });

    test('an invalid amount is refused', () async {
      await expectFailure(
        '/transactions/create Checking 1.2.3 2026-11-05 Groceries',
        CommandRunStatus.failed,
        MoneyStrings.invalidAmount('1.2.3'),
      );
    });

    test('transfer creates both sides and lists the other account', () async {
      await message('/transactions/transfer Checking Savings 200 2026-11-10 Emergency');

      final checking = await rows('/transactions/list Checking');
      final savings = await rows('/transactions/list Savings');
      expect(checking.single.sublist(4), ['Emergency', 'Savings', '-€200.00', '']);
      expect(savings.single.sublist(4), ['', 'Checking', '€200.00', '']);
    });

    test('update changes the amount by id', () async {
      await message('/transactions/create Checking -10 2026-11-05 Groceries');
      final id = onlyTransaction().id;

      expect(await message('/transactions/update $id --amount -47.80'), CliStrings.transactionUpdated(id));
      expect(onlyTransaction().amountCents, -4780);
    });

    test('update of an unknown id passes the domain error', () async {
      await expectFailure(
        '/transactions/update missing --amount 5',
        CommandRunStatus.failed,
        TransactionStrings.notFound,
      );
    });

    test('delete removes the transaction', () async {
      await message('/transactions/create Checking -10 2026-11-05 Groceries');
      final id = onlyTransaction().id;

      expect(await message('/transactions/delete $id'), CliStrings.transactionDeleted(id));
      expect(await rows('/transactions/list Checking'), isEmpty);
    });
  });

  // ---------------------------------------------------------------------------
  // Reconciliation
  // ---------------------------------------------------------------------------

  group('reconciliation', () {
    setUp(() async {
      await createSampleSetup();
      await message('/transactions/create Checking -100 2026-11-05 Groceries');
    });

    test('a matching balance locks the transactions', () async {
      expect(
        await message('/accounts/reconcile Checking 900 2026-11-30'),
        CliStrings.accountReconciled('Checking', '2026-11-30', 1),
      );
      expect((await rows('/transactions/list Checking')).single.last, CliStrings.yesLabel);
    });

    test('a mismatch fails, shows the difference and locks nothing', () async {
      await expectFailure(
        '/accounts/reconcile Checking 890 2026-11-30',
        CommandRunStatus.preconditionFailed,
        CliStrings.reconcileMismatch('€890.00', '€900.00', '-€10.00'),
      );
      expect(onlyTransaction().isReconciled, isFalse);
    });

    test('--adjust adds the difference and reports it', () async {
      expect(
        await message('/accounts/reconcile Checking 890 2026-11-30 --adjust true'),
        '${CliStrings.accountReconciled('Checking', '2026-11-30', 1)} ${CliStrings.adjustmentAdded('-€10.00')}',
      );

      final adjustment = (await rows('/transactions/list Checking')).last;
      expect(adjustment.sublist(1), [
        '2026-11-30',
        '2026-11',
        ReconciliationStrings.adjustmentPayee,
        CategoryStrings.systemEnvelope,
        '',
        '-€10.00',
        CliStrings.yesLabel,
      ]);
      expect((await fields('/budget/summary 2026-11'))[CliStrings.adjustmentsLabel], '-€10.00');
    });

    test('an invalid balance is refused', () async {
      await expectFailure(
        '/accounts/reconcile Checking abc 2026-11-30',
        CommandRunStatus.failed,
        MoneyStrings.invalidAmount('abc'),
      );
    });

    test('a locked transaction changes again after unlock', () async {
      await message('/accounts/reconcile Checking 900 2026-11-30');
      final id = onlyTransaction().id;
      await expectFailure(
        '/transactions/update $id --amount -50',
        CommandRunStatus.preconditionFailed,
        TransactionStrings.locked,
      );

      expect(await message('/transactions/unlock $id'), CliStrings.transactionUnlocked(id));

      await message('/transactions/update $id --amount -50');
      expect(onlyTransaction().amountCents, -5000);
    });

    test('unlock of an unknown id passes the domain error', () async {
      await expectFailure('/transactions/unlock missing', CommandRunStatus.failed, TransactionStrings.notFound);
    });

    test('creating on the statement date shows the warning', () async {
      await message('/accounts/reconcile Checking 900 2026-11-30');

      final text = await message('/transactions/create Checking -5 2026-11-30 Groceries');

      expect(text, endsWith(TransactionStrings.backdated('Checking', '2026-11-30')));
    });

    test('moving a transaction into the reconciled period shows the warning', () async {
      await message('/accounts/reconcile Checking 900 2026-11-30');
      await message('/transactions/create Checking -5 2026-12-05 Groceries');
      final id = store.transactions.getAll().singleWhere((transaction) => !transaction.isReconciled).id;

      expect(
        await message('/transactions/update $id --date 2026-11-20'),
        '${CliStrings.transactionUpdated(id)} ${TransactionStrings.backdated('Checking', '2026-11-30')}',
      );
    });

    test('a date after the statement shows no warning', () async {
      await message('/accounts/reconcile Checking 900 2026-11-30');

      final text = await message('/transactions/create Checking -5 2026-12-01 Groceries');

      expect(text, isNot(contains(TransactionStrings.backdated('Checking', '2026-11-30'))));
    });
  });

  // ---------------------------------------------------------------------------
  // Plans
  // ---------------------------------------------------------------------------

  group('plans', () {
    setUp(createSampleSetup);

    test('set saves the planned amount', () async {
      expect(await message('/plans/set Groceries 2026-11 300'), CliStrings.planSet('Groceries', '2026-11'));

      expect(store.categoryPeriods.getAll().single.plannedCents, 30000);
    });

    test('set refuses a negative amount', () async {
      await expectFailure('/plans/set Groceries 2026-11 -5', CommandRunStatus.failed, PlanStrings.amountNegative);
    });

    test('set plans an off-budget account and its transfers fill the line', () async {
      await message('/transactions/transfer Checking Savings 200 2026-11-10');

      expect(await message('/plans/set Savings 2026-11 300'), CliStrings.planSet('Savings', '2026-11'));
      expect(
        await rows('/budget/categories 2026-11'),
        contains(equals(['Savings', 'saving', '€300.00', '€200.00', '€100.00'])),
      );
    });

    test('copy copies only recurrent categories', () async {
      await message('/plans/set Groceries 2026-11 300');
      await message('/plans/set Salary 2026-11 2500');

      expect(await message('/plans/copy 2026-11 2026-12'), CliStrings.plansCopied(1, '2026-11', '2026-12'));
    });
  });

  // ---------------------------------------------------------------------------
  // Budget
  // ---------------------------------------------------------------------------

  group('budget', () {
    setUp(() async {
      await createSampleSetup();
      await message('/plans/set Groceries 2026-11 300');
      await message('/transactions/create Checking 2500 2026-10-25 Salary --month 2026-11');
      await message('/transactions/create Checking -12.50 2026-11-05 Groceries');
      await message('/transactions/transfer Checking Savings 200 2026-11-10 Emergency');
      await message('/categories/create Loan debt');
      await message('/transactions/create Checking -100 2026-11-07 Loan');
    });

    test('categories shows planned, real and remaining with totals', () async {
      expect(await rows('/budget/categories 2026-11'), [
        ['Salary', 'income', '€0.00', '€2,500.00', '€2,500.00'],
        ['Loan', 'debt', '€0.00', '€100.00', '-€100.00'],
        ['Groceries', 'expense', '€300.00', '€12.50', '€287.50'],
        ['Emergency', 'saving', '€0.00', '€200.00', '-€200.00'],
        ['Savings', 'saving', '€0.00', '€0.00', '€0.00'],
        [CliStrings.totalLabel('income'), '', '€0.00', '€2,500.00', '€2,500.00'],
        [CliStrings.totalLabel('debt'), '', '€0.00', '€100.00', '-€100.00'],
        [CliStrings.totalLabel('expense'), '', '€300.00', '€12.50', '€287.50'],
        [CliStrings.totalLabel('saving'), '', '€0.00', '€200.00', '-€200.00'],
      ]);
    });

    test('summary shows carry in, leftover and planned leftover', () async {
      expect(await fields('/budget/summary 2026-11'), {
        CliStrings.monthLabel: '2026-11',
        CliStrings.carryInLabel: '€1,000.00',
        CliStrings.incomeLabel: '€2,500.00',
        CliStrings.debtLabel: '€100.00',
        CliStrings.expensesLabel: '€12.50',
        CliStrings.savingsLabel: '€200.00',
        CliStrings.adjustmentsLabel: '€0.00',
        CliStrings.leftoverLabel: '€3,187.50',
        CliStrings.plannedLeftoverLabel: '€700.00',
      });
    });

    test('the next month carries in the leftover', () async {
      expect((await fields('/budget/summary 2026-12'))[CliStrings.carryInLabel], '€3,187.50');
    });

    test('an invalid month passes the domain error', () async {
      await expectFailure('/budget/summary 2026-13', CommandRunStatus.failed, DateStrings.invalidBudgetMonth('2026-13'));
    });

    test('year shows the months with amounts and the totals', () async {
      expect(await rows('/budget/year 2026'), [
        ['Salary', 'income', '2026-11', '€0.00', '€2,500.00', '€2,500.00'],
        ['Loan', 'debt', '2026-11', '€0.00', '€100.00', '-€100.00'],
        ['Groceries', 'expense', '2026-11', '€300.00', '€12.50', '€287.50'],
        ['Emergency', 'saving', '2026-11', '€0.00', '€200.00', '-€200.00'],
        [CliStrings.totalLabel('income'), '', '', '€0.00', '€2,500.00', '€2,500.00'],
        [CliStrings.totalLabel('debt'), '', '', '€0.00', '€100.00', '-€100.00'],
        [CliStrings.totalLabel('expense'), '', '', '€300.00', '€12.50', '€287.50'],
        [CliStrings.totalLabel('saving'), '', '', '€0.00', '€200.00', '-€200.00'],
      ]);
    });

    test('an invalid year passes the domain error', () async {
      await expectFailure('/budget/year 26', CommandRunStatus.failed, DateStrings.invalidYear('26'));
    });

    test('years lists the years with data, newest first', () async {
      await message('/plans/set Groceries 2030-01 300');

      final years = [for (final row in await rows('/budget/years')) row.single];

      expect(years, containsAllInOrder(['2030', '2026']));
    });
  });
}
