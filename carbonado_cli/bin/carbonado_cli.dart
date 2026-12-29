import 'dart:io';

import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/bootstrap/cli_options.dart';
import 'package:carbonado_cli/bootstrap/setup_cli_dependencies.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/repl_loop.dart';
import 'package:carbonado_cli/repl/script_runner.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_platform/config/app_version.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

const _productName = 'carbonado';
const _tokenVariable = 'CARBONADO_TOKEN';

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  final parsed = parseCliOptions(args);
  final options = parsed.data;
  if (options == null) {
    stderr
      ..writeln(parsed.message ?? CliStrings.invalidArguments)
      ..writeln(cliUsageText());
    exit(CliExitCode.usageError.value);
  }
  if (options.help) {
    stdout.writeln(cliUsageText());
    exit(CliExitCode.ok.value);
  }
  if (options.version) {
    stdout
      ..writeln(_versionLine())
      ..writeln(CliStrings.disclaimer);
    exit(CliExitCode.ok.value);
  }

  final scriptPath = options.scriptPath;
  if (scriptPath != null && !await File(scriptPath).exists()) {
    stderr.writeln(CliStrings.fileNotFound(scriptPath));
    exit(CliExitCode.usageError.value);
  }
  final scriptLines = scriptPath == null ? null : await File(scriptPath).readAsLines();
  final isScript = scriptLines != null || !stdin.hasTerminal;

  final tokenFile = options.demo ? null : options.tokenFile;
  if (tokenFile != null && !await File(tokenFile).exists()) {
    stderr.writeln(CliStrings.fileNotFound(tokenFile));
    exit(CliExitCode.usageError.value);
  }
  final token = options.demo
      ? null
      : tokenFile == null
      ? _environmentToken()
      : (await File(tokenFile).readAsString()).trim();
  final source = token == null ? ChangeSource.user : ChangeSource.agent;

  await setupCliDependencies(debug: options.debug, dataDir: options.dataDir, source: source.name);

  final console = getIt<ShellConsole>();
  final login = getIt<LoginService>();

  final CliExitCode code;
  if (isScript) {
    code = await runScript(
      openSession: openShellSession,
      console: console,
      login: login,
      nextLine: scriptLines == null ? () => console.readLine('') : linesReader(scriptLines),
      token: token,
      join: options.join,
      restorePath: options.restorePath,
      demo: options.demo,
      accounts: getIt<WebDavAccountService>(),
    );
  } else {
    code = await runRepl(
      openSession: openShellSession,
      console: console,
      login: login,
      token: token,
      join: options.join,
      restorePath: options.restorePath,
      demo: options.demo,
      accounts: getIt<WebDavAccountService>(),
    );
  }

  login.logout();
  exit(code.value);
}

// ---------------------------------------------------------------------------
// Agent token
// ---------------------------------------------------------------------------

String? _environmentToken() {
  final value = Platform.environment[_tokenVariable]?.trim();
  return value == null || value.isEmpty ? null : value;
}

// ---------------------------------------------------------------------------
// Version
// ---------------------------------------------------------------------------

String _versionLine() => '$_productName ${AppVersion.current}';
