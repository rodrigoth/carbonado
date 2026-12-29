import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/bootstrap/setup_cli_dependencies.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/repl_loop.dart';
import 'package:carbonado_cli/repl/script_runner.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/core/change_source.dart';

// ---------------------------------------------------------------------------
// Demo session test suite
// ---------------------------------------------------------------------------

const _wideConsole = 300;

final class _Console implements ShellConsole {
  final List<String> input;
  final List<String> output = [];

  _Console(this.input);

  @override
  int get width => _wideConsole;

  @override
  Future<String?> readLine(String prompt) async => input.isEmpty ? null : input.removeAt(0);

  @override
  Future<String?> readSecret(String prompt) async => throw StateError('The demo asked for a secret');

  @override
  void writeLine(String text) => output.add(text);

  @override
  void writeErrorLine(String text) => output.add(text);

  @override
  void writeInline(String text) => output.add(text);

  @override
  void writeNotice(String text) => output.add(text);
}

void main() {
  late Directory directory;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('carbonado_demo_test');
    await setupCliDependencies(source: ChangeSource.user.name, dataDir: directory.path);
  });

  tearDown(() async {
    getIt<LoginService>().logout();
    await getIt.reset();
    directory.deleteSync(recursive: true);
  });

  _Console useConsole(List<String> input) {
    final console = _Console(input);
    getIt
      ..unregister<ShellConsole>()
      ..registerSingleton<ShellConsole>(console);
    return console;
  }

  Future<CliExitCode> script(List<String> lines) => runScript(
    openSession: openShellSession,
    console: getIt<ShellConsole>(),
    login: getIt<LoginService>(),
    accounts: getIt<WebDavAccountService>(),
    nextLine: linesReader(lines),
    token: null,
    join: null,
    restorePath: null,
    demo: true,
  );

  test('a script runs on the demo data and creates no file', () async {
    final console = useConsole([]);

    expect(await script(['accounts/list', 'accounts/create Mine 2026-01-01']), CliExitCode.ok);
    expect(console.output.join('\n'), contains('Stocks'));
    expect(directory.listSync(recursive: true), isEmpty);
  });

  for (final command in ['sync/run', 'ai/provider', 'tokens/list', 'session/password', 'session/recovery-code']) {
    test('$command does not exist in the demo', () async {
      useConsole([]);

      expect(await script([command]), CliExitCode.usageError);
    });
  }

  test('the interactive shell shows the notice and ends at the logout', () async {
    final console = useConsole(['status', 'session/logout', 'accounts/list']);

    final code = await runRepl(
      openSession: openShellSession,
      console: console,
      login: getIt<LoginService>(),
      accounts: getIt<WebDavAccountService>(),
      token: null,
      join: null,
      restorePath: null,
      demo: true,
    );

    expect(code, CliExitCode.ok);
    expect(console.output.join('\n'), allOf(contains(CliStrings.demoNotice), contains(CliStrings.demoLoginLabel)));
    expect(console.input, ['accounts/list']);
  });
}
