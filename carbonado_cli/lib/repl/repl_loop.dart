import 'dart:async';

import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/banner.dart';
import 'package:carbonado_cli/repl/login_prompt.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/repl/shell_session.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/repository/local_store.dart';

// ---------------------------------------------------------------------------
// Interactive loop
// ---------------------------------------------------------------------------

Future<CliExitCode> runRepl({
  required ShellSession Function(LocalStore store) openSession,
  required ShellConsole console,
  required LoginService login,
  required WebDavAccountService accounts,
  required String? token,
  required JoinRequest? join,
  required String? restorePath,
  required bool demo,
}) async {
  writeBanner(console);

  var pendingRestore = restorePath;
  while (true) {
    final store = await loginSession(
      login,
      accounts,
      console,
      token: token,
      join: join,
      restorePath: pendingRestore,
      demo: demo,
    );
    pendingRestore = null;
    if (store == null) return CliExitCode.loginFailed;
    final session = openSession(store);
    if (demo) writeMessage(console, CliStrings.demoNotice);

    while (login.isLoggedIn) {
      final String? line;
      try {
        line = await _readCommand(console, session, login);
      } on TimeoutException {
        final minutes = session.autoLogoffMinutes;
        login.logoutAfterIdle(minutes);
        console.writeLine('');
        writeMessage(console, CliStrings.autoLoggedOff(minutes));
        break;
      }
      if (line == null) return CliExitCode.ok;

      final result = await session.execute(line, ShellMode.interactive);
      if (result.exitRequested) return CliExitCode.ok;
    }
    if (demo) return CliExitCode.ok;
  }
}

Future<String?> _readCommand(ShellConsole console, ShellSession session, LoginService login) {
  final line = console.readLine(session.prompt);
  if (login.isAgent) return line;
  return line.timeout(Duration(minutes: session.autoLogoffMinutes));
}
