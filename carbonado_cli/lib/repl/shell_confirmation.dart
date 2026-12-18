import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';

// ---------------------------------------------------------------------------
// Confirmation
// ---------------------------------------------------------------------------

const _affirmativeAnswers = {'y', 'yes'};

bool isAffirmative(String? answer) => _affirmativeAnswers.contains(answer?.trim().toLowerCase());

final class ShellConfirmation implements CommandConfirmation {
  final ShellConsole console;
  final ShellMode mode;
  final bool assumeYes;

  const ShellConfirmation({required this.console, required this.mode, required this.assumeYes});

  @override
  Future<bool> confirm(CommandDescriptor command) async {
    if (assumeYes) return true;
    if (mode == ShellMode.script) return false;
    return isAffirmative(await console.readLine(CliStrings.confirmPrompt(command.description)));
  }
}
