import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/app/sync/sync_group.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../../../packages/carbonado_domain/test/sync/fake_webdav_server.dart';
import '../../../packages/carbonado_domain/test/vault/test_vault.dart';

// ---------------------------------------------------------------------------
// /sync test suite
// ---------------------------------------------------------------------------

const _certificateFolder = '../packages/carbonado_domain/test/sync/certificate';
const _fingerprint = '38:94:19:29:77:9D:59:A7:5D:09:BD:60:F7:54:A6:09:4F:4D:17:A8:7D:79:C9:ED:D1:57:10:53:AB:79:C4:FC';
const _checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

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

final class _Unused implements CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Login implements LoginService {
  @override
  bool isAgent = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Progress implements CommandProgress {
  final List<CommandProgressStep> steps = [];

  @override
  void report(CommandProgressStep step) => steps.add(step);
}

final class _Console implements ShellConsole {
  final List<String> secrets = [];

  @override
  int get width => defaultTableWidth;

  @override
  Future<String?> readLine(String prompt) async => null;

  @override
  Future<String?> readSecret(String prompt) async => secrets.isEmpty ? null : secrets.removeAt(0);

  @override
  void writeLine(String text) {}

  @override
  void writeErrorLine(String text) {}

  @override
  void writeInline(String text) {}

  @override
  void writeNotice(String text) {}
}

void main() {
  late FakeWebDavServer server;
  late Directory directory;
  late LocalStore store;
  late VaultService vault;
  late WebDavAccountService accounts;
  late _Console console;
  late _Progress progress;
  late _Login login;
  late CommandRunner runner;

  setUp(() async {
    server = await FakeWebDavServer.start();
    directory = await Directory.systemTemp.createTemp('sync_group_test_');
    store = LocalStore.inMemory();
    vault = await createTestVault(directory);
    accounts = WebDavAccountService(
      vault,
      const NullLogService(),
      path: '${directory.path}/${WebDavAccountService.fileName}',
    );
    console = _Console();
    login = _Login();
    progress = _Progress();
    const log = NullLogService();
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: [
          buildSyncGroup(
            sync: SyncService(store, vault, accounts, log),
            rebuild: RebuildService(store, log),
            accounts: accounts,
            login: login,
            console: console,
          ),
        ],
      ),
      access: _Access(),
      context: CommandContext(progress: progress, files: _Unused()),
      log: log,
    );
  });

  tearDown(() async {
    store.close();
    await server.close();
    await directory.delete(recursive: true);
  });

  Future<CommandRunResult> run(String line) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Yes());
  }

  Future<Map<String, String>> fields(String line) async {
    final result = await run(line);
    expect(result.status, CommandRunStatus.ok, reason: result.message);
    return {for (final field in (result.output! as FieldsOutput).fields) field.label: field.value};
  }

  Future<void> saveAccount() async {
    console.secrets.add(FakeWebDavServer.password);
    final saved = await run('/sync/account ${server.url} ${FakeWebDavServer.user}');
    expect(saved.status, CommandRunStatus.ok, reason: saved.message);
  }

  test('presets lists the providers with an address', () async {
    final result = await run('/sync/presets');

    final rows = (result.output! as TableOutput).rows;
    expect(rows.map((row) => row.cells.first), ['koofr', 'synology']);
  });

  test('status without an account shows it is not set', () async {
    final status = await fields('/sync/status');

    expect(status.values, contains('not set'));
    expect(status.values, contains(store.deviceId));
  });

  test('account asks for the app password and saves the account', () async {
    await saveAccount();

    expect((await accounts.load())!.url, server.url);
    expect((await fields('/sync/status')).values, contains('0'));
  });

  test('an agent cannot change or remove the account, or see its user', () async {
    await saveAccount();
    login.isAgent = true;

    for (final line in ['/sync/account ${server.url} other', '/sync/remove-account']) {
      final result = await run(line);
      expect(result.status, CommandRunStatus.preconditionFailed);
      expect(result.message, CliStrings.syncAgentRefused);
    }
    expect((await accounts.load())!.user, FakeWebDavServer.user);
    expect((await fields('/sync/status')).keys, isNot(contains(CliStrings.syncUserLabel)));
  });

  test('run sends the changes to the server', () async {
    await saveAccount();
    store.accounts.save(_checking);

    final report = await fields('/sync/run');

    expect(report[CliStrings.syncSentLabel], '4');
    expect(server.files.keys.where((path) => path.startsWith('heads/')), hasLength(1));
    expect(progress.steps.map((step) => step.label), containsAll([CliStrings.syncStepKeys, CliStrings.syncStepUpload]));
    final upload = progress.steps.lastWhere((step) => step.label == CliStrings.syncStepUpload);
    expect(upload.done, upload.total);
  });

  test('status counts a new token as a change to send until the next sync', () async {
    await saveAccount();
    await run('/sync/run');
    await vault.addAgentSlot('Agent');

    expect((await fields('/sync/status'))[CliStrings.syncPendingLabel], '1');
    expect((await fields('/sync/run'))[CliStrings.syncSentLabel], '1');
    expect((await fields('/sync/status'))[CliStrings.syncPendingLabel], '0');
  });

  test('run without an account fails', () async {
    expect((await run('/sync/run')).status, isNot(CommandRunStatus.ok));
  });

  test('account on a server with its own certificate needs its fingerprint', () async {
    final secure = await FakeWebDavServer.startSecure(certificateFolder: _certificateFolder);
    addTearDown(secure.close);

    final refused = await run('/sync/account ${secure.url} ${FakeWebDavServer.user}');
    console.secrets.add(FakeWebDavServer.password);
    final saved = await run('/sync/account ${secure.url} ${FakeWebDavServer.user} --certificate $_fingerprint');

    expect(refused.message, contains(_fingerprint));
    expect(saved.status, CommandRunStatus.ok, reason: saved.message);
    expect((await accounts.load())!.certificateSha256, _fingerprint);
  });

  test('rebuild preview lists a field changed without a block, and rebuild fixes it', () async {
    store.accounts.save(_checking);
    store.database.db.execute("UPDATE accounts SET name = 'Wrong' WHERE id = 'acc_1'");

    final preview = await run('/sync/rebuild-preview');
    final rebuilt = await run('/sync/rebuild --yes');

    expect((preview.output! as MessageOutput).text, startsWith('1 value in the local database differs'));
    expect(rebuilt.status, CommandRunStatus.ok, reason: rebuilt.message);
    expect(store.accounts.getById('acc_1')!.name, 'Checking');
  });
}
