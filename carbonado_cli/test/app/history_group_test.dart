import 'package:test/test.dart';
import 'package:carbonado_cli/app/budget/budget_groups.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/app/history/history_group.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

final class _Access implements CommandAccess {
  @override
  bool hasOption(String optionId) => true;

  @override
  bool get hasOpenConfig => true;
}

final class _Answer implements CommandConfirmation {
  final bool confirmed;

  const _Answer({required this.confirmed});

  @override
  Future<bool> confirm(CommandDescriptor command) async => confirmed;
}

final class _Unused implements CommandProgress, CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Login implements LoginService {
  @override
  bool isAgent = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

const _changeColumn = 0;
const _sourceColumn = 1;
const _idColumn = 2;
const _whatColumn = 3;

void main() {
  late LocalStore store;
  late CommandRunner runner;
  late _Login login;

  void open(ChangeSource source) {
    store = LocalStore.inMemory(source: source);
    const log = NullLogService();
    final unused = _Unused();
    login = _Login();
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: [
          ...buildBudgetGroups(store: store, log: log),
          buildHistoryGroup(history: HistoryService(store, log), login: login),
        ],
      ),
      access: _Access(),
      context: CommandContext(progress: unused, files: unused),
      log: log,
    );
  }

  tearDown(() => store.close());

  Future<CommandRunResult> run(String line, {bool confirmed = true}) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Answer(confirmed: confirmed));
  }

  Future<List<List<String>>> rows(String line) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.ok, reason: result.message);
    return [for (final row in (result.output! as TableOutput).rows) row.cells];
  }

  test('list shows the newest change first with formatted values', () async {
    open(ChangeSource.agent);
    await run('/accounts/create Checking 2026-10-01 1000');
    await run('/accounts/update Checking --balance 1250.50');

    final newest = (await rows('/history/list --limit 1')).single;

    expect(newest[_sourceColumn], 'agent');
    expect(newest[_whatColumn], 'Changed account "Checking": starting balance: €1,000.00 → €1,250.50');
  });

  test('list filters by source and table', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');

    expect(await rows('/history/list --source agent'), isEmpty);
    expect(await rows('/history/list --source user --table transactions'), isEmpty);
    expect(await rows('/history/list --table accounts'), isNotEmpty);
  });

  test('item lists the creation and every edit of one row, oldest first', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');
    await run('/accounts/update Checking --name Main');
    final id = store.accounts.getAll().single.id;

    final changes = await rows('/history/item $id');

    expect(changes, hasLength(2));
    expect(changes.every((row) => row[_idColumn] == shortId(id)), isTrue);
    expect(changes.first[_whatColumn], startsWith('Added account "Main"'));
    expect(changes.last[_whatColumn], 'Changed account "Main": name: Checking → Main');
  });

  test('item accepts the short id shown in the list', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');
    final id = store.accounts.getAll().single.id;

    expect(await rows('/history/item ${shortId(id)}'), hasLength(1));
  });

  test('item of an unknown id passes the domain error', () async {
    open(ChangeSource.user);

    final result = await run('/history/item ffffffff');

    expect(result.status, CommandRunStatus.failed);
    expect(result.message, HistoryStrings.itemNotFound('ffffffff'));
  });

  test('a created item is one line with its meaningful fields', () async {
    open(ChangeSource.agent);
    await run('/accounts/create Visa 2026-10-01');
    await run('/categories/create Dining expense');
    await run('/transactions/create Visa -12.80 2026-11-17 Dining --payee Cafe');

    final created = (await rows('/history/list --table transactions')).single;

    expect(
      created[_whatColumn],
      'Added transaction "Cafe" of 2026-11-17: account: Visa · category: Dining · amount: -€12.80',
    );
  });

  test('the limit counts saves, so a creation is never cut', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');
    await run('/accounts/update Checking --name Main');

    final lines = await rows('/history/list --table accounts --limit 2');

    expect([for (final line in lines) line[_whatColumn]], [startsWith('Changed'), startsWith('Added')]);
  });

  test('a changed category shows the category names', () async {
    open(ChangeSource.agent);
    await run('/accounts/create Checking 2026-10-01');
    await run('/categories/create Groceries expense');
    await run('/categories/create Dining expense');
    await run('/transactions/create Checking -12.50 2026-11-05 Groceries');
    final id = store.transactions.getAll().single.id;
    await run('/transactions/update $id --category Dining');

    final newest = (await rows('/history/list --limit 1')).single;

    expect(newest[_whatColumn], 'Changed transaction of 2026-11-05: category: Groceries → Dining');
  });

  test('discard removes the changes since the login', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');
    store.startSession();
    await run('/accounts/update Checking --name Mistake');

    final result = await run('/history/discard');

    expect((result.output! as MessageOutput).text, CliStrings.historyDiscarded(1));
    expect(store.accounts.getAll().single.name, 'Checking');
  });

  test('discard accepts a number shown by unsent', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');
    await run('/accounts/update Checking --name First');
    await run('/accounts/update First --name Second');
    final change = (await rows('/history/unsent')).first[_changeColumn];

    expect((await run('/history/discard --from $change')).status, CommandRunStatus.ok);

    expect(store.accounts.getAll().single.name, 'First');
  });

  test('a discard that is not confirmed changes nothing', () async {
    open(ChangeSource.user);
    await run('/accounts/create Checking 2026-10-01');

    final result = await run('/history/discard', confirmed: false);

    expect(result.status, isNot(CommandRunStatus.ok));
    expect(store.accounts.getAll(), hasLength(1));
  });

  test('an agent cannot discard', () async {
    open(ChangeSource.agent);
    await run('/accounts/create Checking 2026-10-01');
    login.isAgent = true;

    expect((await run('/history/discard')).message, CliStrings.historyAgentRefused);
    expect(store.accounts.getAll(), hasLength(1));
  });

  test('an unknown source is a usage error', () async {
    open(ChangeSource.user);

    expect((await run('/history/list --source robot')).status, CommandRunStatus.usageError);
  });
}
