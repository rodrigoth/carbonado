import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/budget/budget_groups.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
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

final class _Unused implements CommandProgress {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Files implements CommandFiles {
  static const String missingMessage = 'File not found.';

  final Map<String, Uint8List> contents = {};

  @override
  Future<OpResult<Uint8List>> readBytes(String path) async {
    final bytes = contents[path];
    return bytes == null
        ? const OpResult.fail(code: OpErrorCode.notFound, message: missingMessage)
        : OpResult.okData(bytes);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

// ---------------------------------------------------------------------------
// /import command test suite
// ---------------------------------------------------------------------------

void main() {
  const bankFile = 'bank.csv';
  const bankCsv =
      'Date;Payee;Amount;Memo\n'
      '05/11/2026;Market;-12,50;weekly\n'
      '06/11/2026;Transfer;-100,00;\n'
      'bad;Broken;1,00;\n';
  late LocalStore store;
  late CommandRunner runner;
  late _Files files;

  setUp(() {
    store = LocalStore.inMemory();
    const log = NullLogService();
    files = _Files()..contents[bankFile] = Uint8List.fromList(utf8.encode(bankCsv));
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: buildBudgetGroups(store: store, log: log),
      ),
      access: _Access(),
      context: CommandContext(progress: _Unused(), files: files),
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

  Future<void> expectFailure(String line, String expectedMessage) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.failed);
    expect(result.message, expectedMessage);
  }

  Future<void> createSetup() async {
    await message('/accounts/create Checking 2026-10-01');
    await message('/accounts/create Savings 2026-10-01');
    await message('/categories/create Groceries expense');
    await message('/import/profile Checking ";" 1 dd/MM/yyyy 3 --payee 2 --notes 4');
  }

  Future<List<String>> stagedIds() async => [for (final row in await rows('/import/list')) row.first];

  group('profile', () {
    test('saves the column mapping of the account', () async {
      await message('/accounts/create Checking 2026-10-01');

      expect(
        await message('/import/profile Checking , 2 yyyy-MM-dd 4 --payee 1,3 --decimal . --encoding latin1 --skip 0'),
        CliStrings.importProfileSaved('Checking'),
      );
      final profile = store.importProfiles.getByAccount(store.accounts.getAll().single.id)!;
      expect(profile.delimiter, ',');
      expect(profile.payeeColumns, [1, 3]);
      expect(profile.decimalSeparator, '.');
      expect(profile.skipLines, 0);
    });

    test('saves money out and money in without an amount', () async {
      await message('/accounts/create Checking 2026-10-01');
      await message('/import/profile Checking ";" 1 dd/MM/yyyy --money-out 3 --money-in 4');

      final profile = store.importProfiles.getAll().single;
      expect(profile.amountColumn, isNull);
      expect(profile.moneyOutColumn, 3);
      expect(profile.moneyInColumn, 4);
    });

    test('passes the domain error for a bad date format', () async {
      await message('/accounts/create Checking 2026-10-01');

      await expectFailure('/import/profile Checking ";" 1 MM/yyyy 3', ImportStrings.dateFormatInvalid('MM/yyyy'));
    });
  });

  group('preview and stage', () {
    test('preview shows the rows and the skipped lines without staging', () async {
      await createSetup();

      expect(await rows('/import/preview Checking $bankFile'), [
        ['2', '2026-11-05', 'Market', 'weekly', '-€12.50', ''],
        ['3', '2026-11-06', 'Transfer', '', '-€100.00', ''],
        ['4', '', '', '', '', ImportStrings.lineDateInvalid('bad')],
      ]);
      expect(await rows('/import/list'), isEmpty);
    });

    test('stage reports new, refreshed and skipped rows', () async {
      await createSetup();

      expect(
        await message('/import/stage Checking $bankFile'),
        '${CliStrings.importStaged(2)} ${CliStrings.importLineSkipped(4, ImportStrings.lineDateInvalid('bad'))}',
      );
      expect(
        await message('/import/stage Checking $bankFile'),
        [
          CliStrings.importStaged(0),
          CliStrings.importRefreshedCount(2),
          CliStrings.importLineSkipped(4, ImportStrings.lineDateInvalid('bad')),
        ].join(' '),
      );
    });

    test('an account without a mapping and a missing file fail', () async {
      await createSetup();
      await expectFailure('/import/stage Savings $bankFile', ImportStrings.profileNotFound);
      await expectFailure('/import/stage Checking missing.csv', _Files.missingMessage);
    });
  });

  group('list', () {
    test('shows the staged rows with their possible duplicates', () async {
      await createSetup();
      await message('/transactions/create Checking -12,50 2026-11-07 Groceries --payee Typed');
      await message('/import/stage Checking $bankFile');
      final listed = await rows('/import/list Checking');

      expect(
        [for (final row in listed) row.skip(1).toList()],
        [
          ['Checking', '2026-11-05', 'Market', '-€12.50', CliStrings.importPossibleDuplicate('2026-11-07', 'Typed')],
          ['Checking', '2026-11-06', 'Transfer', '-€100.00', ''],
        ],
      );
      expect(listed.first.first, hasLength(8));
      expect(await rows('/import/list Savings'), isEmpty);
    });
  });

  group('suggestions', () {
    test('list shows them and post-suggested posts their rows', () async {
      await createSetup();
      SettingsService(store, const NullLogService()).setImportSuggestions(true);
      await message('/transactions/create Checking -8,00 2026-10-07 Groceries --payee Market');
      await message('/transactions/transfer Checking Savings 50,00 2026-10-08 --payee Transfer');
      await message('/import/stage Checking $bankFile');

      expect(
        [for (final row in await rows('/import/list')) row.last],
        ['Groceries', CliStrings.importSuggestedTransfer('Savings')],
      );
      expect(await message('/import/post-suggested Savings'), CliStrings.importPostedSuggested(0));
      expect(await message('/import/post-suggested Checking'), CliStrings.importPostedSuggested(2));
      expect(await stagedIds(), isEmpty);
    });

    test('post-suggested fails when the setting is off', () async {
      await createSetup();
      await message('/transactions/create Checking -8,00 2026-10-07 Groceries --payee Market');
      await message('/import/stage Checking $bankFile');

      final result = await run('/import/post-suggested');

      expect(result.status, CommandRunStatus.preconditionFailed);
      expect(result.message, CliStrings.importSuggestionsOff);
      expect(await stagedIds(), hasLength(2));
    });
  });

  group('post, link and discard', () {
    test('post creates a transaction with a category or a transfer', () async {
      await createSetup();
      await message('/import/stage Checking $bankFile');
      final ids = await stagedIds();

      expect(await message('/import/post ${ids.first} Groceries'), startsWith('Transaction '));
      expect(await message('/import/post ${ids.last} --transfer Savings'), startsWith('Transaction '));
      expect(await rows('/import/list'), isEmpty);
      final savings = store.accounts.getAll().firstWhere((account) => account.name == 'Savings');
      expect(store.transactions.getAll().where((tx) => tx.accountId == savings.id).single.amountCents, 10000);
    });

    test('post without a category on a budget account fails and keeps the row', () async {
      await createSetup();
      await message('/import/stage Checking $bankFile');
      final result = await run('/import/post ${(await stagedIds()).first}');

      expect(result.status, CommandRunStatus.failed);
      expect(await stagedIds(), hasLength(2));
    });

    test('link marks the possible duplicate as imported', () async {
      await createSetup();
      await message('/transactions/create Checking -12,50 2026-11-05 Groceries');
      await message('/import/stage Checking $bankFile');
      final transaction = store.transactions.getAll().single;

      expect(await message('/import/link ${(await stagedIds()).first}'), CliStrings.importLinked(transaction.id));
      expect(store.transactions.getById(transaction.id)!.importFingerprint, isNotNull);
      expect(await stagedIds(), hasLength(1));
    });

    test('link without a match fails', () async {
      await createSetup();
      await message('/import/stage Checking $bankFile');

      await expectFailure('/import/link ${(await stagedIds()).first}', ImportStrings.noMatch);
    });

    test('discard removes one row and discard-all the rest', () async {
      await createSetup();
      await message('/import/stage Checking $bankFile');

      expect(await message('/import/discard ${(await stagedIds()).first}'), CliStrings.importDiscarded);
      expect(await message('/import/discard-all Checking'), CliStrings.importDiscardedAll(1));
      expect(await stagedIds(), isEmpty);
    });

    test('discard-duplicates removes only the possible duplicates', () async {
      await createSetup();
      await message('/transactions/create Checking -12,50 2026-11-05 Groceries');
      await message('/import/stage Checking $bankFile');

      expect(await message('/import/discard-duplicates Checking'), CliStrings.importDiscardedAll(1));
      expect(await stagedIds(), hasLength(1));
      expect(await message('/import/discard-duplicates'), CliStrings.importDiscardedAll(0));
    });

    test('an unknown id fails', () async {
      await createSetup();

      await expectFailure('/import/discard zzzz', ImportStrings.stagedNotFound('zzzz'));
    });
  });
}
