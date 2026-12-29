import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/console/text_renderer.dart';
import 'package:carbonado_cli/repl/shell_builtins.dart';
import 'package:carbonado_cli/repl/shell_confirmation.dart';
import 'package:carbonado_cli/repl/shell_navigator.dart';
import 'package:carbonado_cli/repl/shell_prompt.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Shell session
// ---------------------------------------------------------------------------

final class ShellSession {
  final CommandRegistry _registry;
  final CommandAccess _access;
  final ShellConsole _console;
  final ShellNavigator _navigator;
  final CommandRunner _runner;
  final SettingsService _settings;
  late final ShellBuiltins _builtins;
  late final ShellPrompt _prompt;

  ShellSession({
    required CommandRegistry registry,
    required CommandAccess access,
    required this._runner,
    required this._settings,
    required ShellConsole console,
    required LoginService login,
  }) : _registry = registry,
       _access = access,
       _console = console,
       _navigator = ShellNavigator(registry: registry, access: access) {
    _builtins = ShellBuiltins(
      registry: registry,
      access: access,
      navigator: _navigator,
      console: console,
      login: login,
    );
    _prompt = ShellPrompt(
      navigator: _navigator,
    );
  }

  String get prompt => _prompt.build();

  int get autoLogoffMinutes => _settings.autoLogoffMinutes;

  Future<ShellLineResult> execute(String line, ShellMode mode) async {
    final tokens = tokenizeCommandLine(line);
    final words = tokens.data;
    if (words == null) return reportUsageError(_console, tokens.message ?? CliStrings.invalidArguments);
    if (words.isEmpty) return shellLineOk;

    final parsed = parseCommandLine(words);
    final command = parsed.data;
    if (command == null) return reportUsageError(_console, parsed.message ?? CliStrings.invalidArguments);

    _settings.refreshCurrency();
    final result = await _dispatch(command, mode);
    _reportMovedDirectory();
    return result;
  }

  Future<ShellLineResult> _dispatch(CommandLine command, ShellMode mode) async {
    final path = _navigator.cwd.resolve(command.target);
    final isFolderCommand = _registry.findVisible(path, _access) is CommandLeafNode;
    if (!isFolderCommand && _builtins.isBuiltin(command.target)) return _builtins.run(command, mode);

    final query = command.query;
    if (query != null) return _showChoices(path, command, query);

    final result = await _runner.run(
      path,
      command.arguments,
      ShellConfirmation(console: _console, mode: mode, assumeYes: command.assumeYes),
    );
    return _report(result, mode);
  }

  ShellLineResult _report(CommandRunResult result, ShellMode mode) {
    if (result.status == CommandRunStatus.ok) {
      final output = result.output;
      if (output != null) writeLines(_console, renderOutput(output, width: _console.width));
    } else if (result.status == CommandRunStatus.cancelled && mode == ShellMode.script) {
      writeFailure(_console, CliStrings.destructiveNeedsYes);
    } else {
      writeFailure(_console, result.message ?? CliStrings.commandFailed);
    }
    return ShellLineResult(code: CliExitCode.fromRunStatus(result.status));
  }

  ShellLineResult _showChoices(CommandPath path, CommandLine line, ValueQuery query) {
    final node = _registry.findVisible(path, _access);
    if (node is! CommandLeafNode) return reportUsageError(_console, CliStrings.commandNotFound(path));

    final param = _queriedParam(node.command, line, query);
    final chosen = param.data;
    if (chosen == null) return reportUsageError(_console, param.message ?? CliStrings.invalidArguments);

    final values = chosen.validValues;
    if (values.isEmpty) {
      writeLines(_console, renderOutput(parameterTable([chosen]), width: _console.width));
    } else {
      final table = TableOutput(
        columns: const [CliStrings.choiceColumnValue],
        rows: [
          for (final value in values) CommandTableRow([value]),
        ],
      );
      writeLines(_console, renderOutput(table, width: _console.width));
    }
    return shellLineOk;
  }

  OpResult<CommandParam> _queriedParam(CommandDescriptor command, CommandLine line, ValueQuery query) {
    final name = query.name;
    if (name != null) {
      final named = command.params.where((candidate) => candidate.name == name).firstOrNull;
      if (named == null) return _invalidParam(CommandStrings.unknownParameter(name));
      return OpResult.okData(named);
    }

    final given = line.arguments.map((argument) => argument.name).whereType<String>().toSet();
    final free = command.params.where((candidate) => !given.contains(candidate.name)).toList(growable: false);
    if (query.position >= free.length) return _invalidParam(CommandStrings.tooManyArguments(free.length));
    return OpResult.okData(free[query.position]);
  }

  OpResult<CommandParam> _invalidParam(String message) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: message);
  }

  void _reportMovedDirectory() {
    final hidden = _navigator.moveToVisibleParent();
    if (hidden != null) writeFailure(_console, CliStrings.movedToParent(hidden, _navigator.cwd));
  }
}
