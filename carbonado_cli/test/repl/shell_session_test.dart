import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/bootstrap/setup_cli_dependencies.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/repl/shell_session.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/core/change_source.dart';

// ---------------------------------------------------------------------------
// Shell session test suite
// ---------------------------------------------------------------------------

const _wideConsole = 300;
const _password = 'correct horse';

final class _Console implements ShellConsole {
  final List<String> output = [];

  @override
  int get width => _wideConsole;

  @override
  void writeLine(String text) => output.add(text);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late Directory directory;
  late _Console console;
  late ShellSession session;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('carbonado_shell_session_test');
    await setupCliDependencies(source: ChangeSource.user.name, dataDir: directory.path);
    console = _Console();
    getIt
      ..unregister<ShellConsole>()
      ..registerSingleton<ShellConsole>(console);

    final login = getIt<LoginService>();
    await login.createPassword(name: 'Ada', password: _password, confirmPassword: _password);
    login.confirmRecoveryCodeSaved();
    session = openShellSession(login.store!);
  });

  tearDown(() async {
    getIt<LoginService>().logout();
    await getIt.reset();
    directory.deleteSync(recursive: true);
  });

  Future<String> run(String line) async {
    console.output.clear();
    final result = await session.execute(line, ShellMode.interactive);
    expect(result.code, CliExitCode.ok);
    return console.output.join('\n');
  }

  for (final (folder, label) in [
    ('backup', CliStrings.backupLastLabel),
    ('sync', CliStrings.syncServerLabel),
    ('ai', CliStrings.columnProvider),
  ]) {
    test('status inside $folder runs the command of the folder', () async {
      await run('cd $folder');

      expect(await run('status'), allOf(contains(label), isNot(contains(CliStrings.sessionLabel))));
    });
  }

  for (final folder in ['/', 'accounts']) {
    test('status inside $folder shows the session state', () async {
      await run('cd $folder');

      expect(await run('status'), contains(CliStrings.sessionLabel));
    });
  }

  test('the other built-in commands run inside a folder with a status command', () async {
    await run('cd backup');

    expect(await run('pwd'), '/backup');
    expect(await run('ls'), contains('status'));
    expect(await run('help'), contains(CliStrings.statusDescription));
    await run('cd ..');
    expect(await run('pwd'), '/');
  });
}
