import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/login_prompt.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/repl/shell_session.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/repository/local_store.dart';

// ---------------------------------------------------------------------------
// Script mode
// ---------------------------------------------------------------------------

const _commentMarker = '#';

Future<String?> Function() linesReader(List<String> lines) {
  var index = 0;
  return () async => index < lines.length ? lines[index++] : null;
}

Future<CliExitCode> runScript({
  required ShellSession Function(LocalStore store) openSession,
  required ShellConsole console,
  required LoginService login,
  required WebDavAccountService accounts,
  required Future<String?> Function() nextLine,
  required String? token,
  required JoinRequest? join,
  required String? restorePath,
  required bool demo,
}) async {
  final store = await loginSession(
    login,
    accounts,
    console,
    token: token,
    join: join,
    restorePath: restorePath,
    demo: demo,
  );
  if (store == null) return CliExitCode.loginFailed;
  final session = openSession(store);

  var lineNumber = 0;
  while (true) {
    final line = await nextLine();
    if (line == null) return CliExitCode.ok;
    lineNumber++;

    final command = line.trim();
    if (command.isEmpty || command.startsWith(_commentMarker)) continue;

    final result = await session.execute(command, ShellMode.script);
    if (result.code != CliExitCode.ok) {
      writeFailure(console, CliStrings.scriptLineFailed(lineNumber));
      return result.code;
    }
    if (result.exitRequested) return CliExitCode.ok;
  }
}
