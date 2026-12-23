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
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/investment.dart';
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

final class _No implements CommandConfirmation {
  @override
  Future<bool> confirm(CommandDescriptor command) async => false;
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
      registry: CommandRegistry.build(
        core: buildBudgetGroups(store: store, log: log),
      ),
      access: _Access(),
      context: CommandContext(progress: unused, files: unused),
      log: log,
    );
  });

  tearDown(() => store.close());

  Future<CommandRunResult> run(String line, {bool confirmed = true}) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, confirmed ? _Yes() : _No());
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

  Future<void> createHoldings() async {
    await message('/accounts/create Checking 2026-10-01 5000');
    await message('/accounts/create PEA 2026-10-01 --on-budget false --type pea --institution Fortuneo --owner Ana');
    await message('/accounts/create Livret 2026-10-01 --on-budget false --type livret');
    await message('/investments/create PEA "ETF World" equities --isin FR0000120271');
    await message('/investments/create Livret Savings cash');
    await message('/investments/set-amount PEA "ETF World" 2026-10 6000');
    await message('/investments/set-amount Livret Savings 2026-10 2000');
  }

  // ---------------------------------------------------------------------------
  // Holdings
  // ---------------------------------------------------------------------------

  group('holdings', () {
    test('list shows each holding with its account and risk', () async {
      await createHoldings();

      expect(await rows('/investments/list'), [
        ['ETF World', 'PEA', 'Fortuneo', 'Ana', 'equities', 'high', '6\u202F000,00\u00A0€', '2026-10', 'FR0000120271'],
        ['Savings', 'Livret', '', '', 'cash', 'very low', '2\u202F000,00\u00A0€', '2026-10', ''],
      ]);
    });

    test('set-amount changes the account balance', () async {
      await createHoldings();

      expect(
        await message('/investments/set-amount PEA "ETF World" 2026-11 6500'),
        '${CliStrings.holdingAmountSet('ETF World', '2026-11')} '
        '${CliStrings.holdingBalance('PEA', '2026-11', '6\u202F500,00\u00A0€')}',
      );
      expect((await rows('/accounts/list'))[1][3], '6\u202F500,00\u00A0€');
    });

    test('update changes the name, the class and the ISIN', () async {
      await createHoldings();

      expect(
        await message('/investments/update PEA "ETF World" --name Bonds --class bonds --isin ""'),
        CliStrings.holdingUpdated('Bonds'),
      );

      final row = (await rows('/investments/list')).first;
      expect([row[0], row[4], row[8]], ['Bonds', 'bonds', '']);
    });

    test('delete removes the holding', () async {
      await createHoldings();

      expect(await message('/investments/delete PEA "ETF World"'), CliStrings.holdingDeleted('ETF World'));

      expect([for (final row in await rows('/investments/list')) row.first], ['Savings']);
    });

    test('delete asks for a confirmation', () async {
      await createHoldings();

      final result = await run('/investments/delete PEA "ETF World"', confirmed: false);

      expect(result.status, CommandRunStatus.cancelled);
      expect((await rows('/investments/list')).length, 2);
    });

    test('a holding without an amount has empty cells', () async {
      await message('/accounts/create PEA 2026-10-01 --on-budget false');
      await message('/investments/create PEA "ETF World" equities');

      expect((await rows('/investments/list')).single.sublist(6), ['', '', '']);
    });

    test('an investment account can have the name of a current account', () async {
      await createHoldings();
      await message('/accounts/create Livret 2026-10-01');

      expect(await message('/investments/create Livret Bonus cash'), CliStrings.holdingCreated('Bonus'));
    });

    test('two holdings with the same name need a new name first', () async {
      await createHoldings();
      final world = store.investments.getAll().firstWhere((holding) => holding.name == 'ETF World');
      store.investments.save(
        Investment(id: 'copy', accountId: world.accountId, name: world.name, assetClass: AssetClass.equities),
      );

      for (final line in [
        '/investments/set-amount PEA "ETF World" 2026-11 100',
        '/investments/sell PEA "ETF World" 2026-11 100',
        '/investments/delete PEA "ETF World"',
      ]) {
        await expectFailure(line, CommandRunStatus.failed, CliStrings.holdingAmbiguous('ETF World', 'PEA'));
      }

      await message('/investments/update PEA "ETF World" --name "ETF World 2"');
      await message('/investments/set-amount PEA "ETF World" 2026-11 100');
    });

    test('list refuses an invalid month without accounts', () async {
      await expectFailure(
        '/investments/list banana',
        CommandRunStatus.failed,
        DateStrings.invalidBudgetMonth('banana'),
      );
    });

    test('a current account is refused', () async {
      await createHoldings();

      final result = await run('/investments/create Checking "ETF World" equities');

      expect(result.status, CommandRunStatus.usageError);
    });

    test('a holding of another account is not found', () async {
      await createHoldings();

      await expectFailure(
        '/investments/set-amount Livret "ETF World" 2026-10 100',
        CommandRunStatus.failed,
        CliStrings.holdingNotFound('ETF World', 'Livret'),
      );
    });

    test('a balance adjustment cannot be deleted', () async {
      await createHoldings();
      final pea = store.accounts.getAll().firstWhere((account) => account.name == 'PEA');
      final adjustment = store.transactions.getAll().firstWhere((row) => row.accountId == pea.id);

      await expectFailure(
        '/transactions/delete ${adjustment.id}',
        CommandRunStatus.preconditionFailed,
        InvestmentStrings.adjustmentCalculated,
      );
    });

    test('sell sells everything and moves the money to the cash', () async {
      await createHoldings();

      expect(
        await message('/investments/sell PEA "ETF World" 2026-11 6200'),
        '${CliStrings.holdingSold('ETF World', '6\u202F200,00\u00A0€')} '
        '${CliStrings.holdingBalance('PEA', '2026-11', '6\u202F200,00\u00A0€')}',
      );

      final october = {for (final row in await rows('/investments/list 2026-10')) row[0]: row[6]};
      expect(october['ETF World'], '6\u202F000,00\u00A0€');
      expect((await rows('/investments/list 2026-12')).length, 2);
      expect((await rows('/investments/list 2026-12 --sold true')).length, 3);
    });

    test('sell can sell only a part', () async {
      await createHoldings();

      expect(
        await message('/investments/sell PEA "ETF World" 2026-11 1000 --part true'),
        contains(CliStrings.holdingPartSold('ETF World', '1\u202F000,00\u00A0€')),
      );

      final amounts = {for (final row in await rows('/investments/list 2026-11')) row[0]: row[6]};
      expect(amounts['ETF World'], '5\u202F000,00\u00A0€');
      expect(amounts[InvestmentStrings.cashName], '1\u202F000,00\u00A0€');
    });
  });

  // ---------------------------------------------------------------------------
  // Allocation
  // ---------------------------------------------------------------------------

  group('allocation', () {
    test('shows the share, the target and the risk summary', () async {
      await createHoldings();
      expect([for (final row in await rows('/investments/allocation')) row.last], everyElement(''));
      expect(
        await message('/investments/set-target --equities 60 --cash 40'),
        CliStrings.targetSet('equities 60%, cash 40%'),
      );

      final result = await run('/investments/allocation');
      final table = result.output! as TableOutput;
      final cells = {for (final row in table.rows) row.cells.first: row.cells.sublist(1)};

      expect(cells['equities'], ['high', '6\u202F000,00\u00A0€', '75.0%', '60%']);
      expect(cells['cash'], ['very low', '2\u202F000,00\u00A0€', '25.0%', '40%']);
      expect(cells['crypto'], ['very high', '0,00\u00A0€', '0.0%', '0%']);
      expect(table.note, contains(InvestmentStrings.riskSummary(25, 0, 75)));
    });

    test('has no risk summary without holdings', () async {
      final result = await run('/investments/allocation');

      expect((result.output! as TableOutput).note, isNull);
    });

    test('set-target needs a total of 100', () async {
      await expectFailure(
        '/investments/set-target --equities 60',
        CommandRunStatus.failed,
        InvestmentStrings.targetTotal(60),
      );
    });

    test('use-current-target needs an amount', () async {
      final result = await run('/investments/use-current-target');

      expect(result.message, CliStrings.currentTargetEmpty);
    });

    test('use-current-target saves the current percentages', () async {
      await createHoldings();

      await message('/investments/use-current-target');

      final targets = {for (final row in await rows('/investments/allocation')) row.first: row.last};
      expect([targets['equities'], targets['cash'], targets['bonds']], ['75%', '25%', '0%']);
    });

    test('split shares an amount between the classes below their target', () async {
      await createHoldings();
      await expectFailure(
        '/investments/split 1000',
        CommandRunStatus.preconditionFailed,
        InvestmentStrings.targetMissing,
      );
      await message('/investments/set-target --equities 60 --cash 40');

      final parts = {for (final row in await rows('/investments/split 1000')) row.first: row.last};

      expect(parts['equities'], '0,00\u00A0€');
      expect(parts['cash'], '1\u202F000,00\u00A0€');
    });

    test('classes explains every class', () async {
      final classes = await rows('/investments/classes');

      expect(classes.length, 6);
      expect(classes.first, ['crypto', 'very high', InvestmentStrings.riskExplanations['crypto']]);
    });
  });

  // ---------------------------------------------------------------------------
  // Limits
  // ---------------------------------------------------------------------------

  group('limits', () {
    test('shows the deposits, the limit and the 5-year date', () async {
      await message('/accounts/create Checking 2026-10-01 5000');
      await message(
        '/accounts/create PEA 2026-10-01 0 false --type pea --owner Ana --opening-date 2020-03-15 --prior-deposits 151000',
      );
      await message('/accounts/create PME 2026-10-01 0 false --type peaPme');
      await message('/transactions/transfer Checking PEA 1000 2026-10-15');

      final result = await run('/investments/limits');
      final table = result.output! as TableOutput;

      expect(table.rows.first.cells, [
        'PEA',
        'Ana',
        '152\u202F000,00\u00A0€',
        '152\u202F000,00\u00A0€',
        '150\u202F000,00\u00A0€',
        InvestmentStrings.depositOver('2\u202F000,00\u00A0€'),
        '2020-03-15',
        '2025-03-15, ${InvestmentStrings.fiveYearsReached}',
      ]);
      expect(table.rows.last.cells.sublist(5), [InvestmentStrings.depositLeft('225\u202F000,00\u00A0€'), '', '']);
      expect(table.note, '${InvestmentStrings.depositOwnerNeeded} ${InvestmentStrings.priorDepositsNeeded}');
    });

    test('shows the limit for both accounts and changes the fields', () async {
      await message('/accounts/create PEA 2026-10-01 0 false --type pea --owner Ana');
      await message('/accounts/create PME 2026-10-01 0 false --type peaPme --owner Ana --prior-deposits 200000');
      await message('/accounts/update PEA --prior-deposits 10000');

      final row = (await rows('/investments/limits')).first;

      expect(row[3], '210\u202F000,00\u00A0€');
      expect(row[4], CliStrings.combinedLimit('225\u202F000,00\u00A0€'));
      expect(row[5], InvestmentStrings.depositLeft('15\u202F000,00\u00A0€'));
      await expectFailure(
        '/accounts/update PEA --prior-deposits abc',
        CommandRunStatus.failed,
        MoneyStrings.invalidAmount('abc'),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------------

  group('status', () {
    test('shows the cushion and the accounts updated', () async {
      final now = DateTime.now();
      final month = '${BudgetMonth(year: now.year, month: now.month)}';
      final previous = '${BudgetMonth(year: now.year, month: now.month).previous()}';
      expect((await fields('/investments/status'))[CliStrings.cushionLabel], CliStrings.cushionNotAvailable);

      await message('/accounts/create Checking 2026-01-01 5000');
      await message('/accounts/create Livret 2026-01-01 6000 false --type livret');
      await message('/categories/create Groceries expense');
      await message('/transactions/create Checking -2400 $previous-10 Groceries');
      await message('/investments/create Livret Savings cash');
      await message('/investments/set-amount Livret Savings $month 6000');

      final status = await fields('/investments/status');
      expect(
        status[CliStrings.cushionLabel],
        '${InvestmentStrings.safetyCushion(2, 5)} ${InvestmentStrings.cushionBasis(1)}',
      );
      expect(status[CliStrings.reminderLabel], InvestmentStrings.monthlyReminder(month, 1, 1));
      expect(status.containsKey(CliStrings.lockedMonthLabel), isFalse);
    });

    test('shows a locked month that differs from its holdings', () async {
      await createHoldings();
      await message('/accounts/reconcile PEA 6000 2026-10-31');
      await message('/transactions/transfer Checking PEA 500 2026-10-15');

      expect(
        (await fields('/investments/status'))[CliStrings.lockedMonthLabel],
        InvestmentStrings.lockedMonth('PEA', '2026-10', '6\u202F500,00\u00A0€', '6\u202F000,00\u00A0€'),
      );
    });
  });
}
