import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/backup/backup_group.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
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

// ---------------------------------------------------------------------------
// Backup group test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  const password = 'correct horse';
  late Directory directory;
  late LocalStore store;
  late _Login login;
  late CommandRunner runner;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('carbonado_backup_group_test');
    final vault = VaultService(log, path: '${directory.path}/${VaultService.folderName}');
    await vault.create(name: 'Ada', password: password, confirmPassword: password);
    final key = vault.savePending().data!;
    store = LocalStore.open(key: key, path: '${directory.path}/app.db');
    login = _Login();
    final unused = _Unused();
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: [buildBackupGroup(backups: BackupService(store, vault, log), login: login)],
      ),
      access: _Access(),
      context: CommandContext(progress: unused, files: unused),
      log: log,
    );
  });

  tearDown(() {
    store.close();
    directory.deleteSync(recursive: true);
  });

  Future<CommandRunResult> run(String line) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Yes());
  }

  test('save needs a file the first time, then updates the same one', () async {
    final file = File('${directory.path}/one.backup');

    expect((await run('/backup/save')).message, CliStrings.backupFileNeeded);
    expect((await run('/backup/save "${file.path}"')).status, CommandRunStatus.ok);
    file.writeAsStringSync('old');
    expect((await run('/backup/save')).status, CommandRunStatus.ok);

    expect((await run('/backup/verify')).status, CommandRunStatus.ok);
  });

  test('verify reports a damaged backup', () async {
    final file = File('${directory.path}/one.backup');
    await run('/backup/save "${file.path}"');
    file.writeAsStringSync('damaged');

    expect((await run('/backup/verify')).message, BackupStrings.verifyFailed);
  });

  test('an agent cannot save, but can see the status', () async {
    login.isAgent = true;
    final file = File('${directory.path}/one.backup');

    expect((await run('/backup/save "${file.path}"')).message, CliStrings.backupAgentRefused);
    expect(file.existsSync(), isFalse);
    expect((await run('/backup/status')).status, CommandRunStatus.ok);
  });
}
