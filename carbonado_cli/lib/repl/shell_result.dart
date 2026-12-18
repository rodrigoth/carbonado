import 'package:carbonado_cli/app/cli_exit_code.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/console/text_renderer.dart';

// ---------------------------------------------------------------------------
// Shell line result
// ---------------------------------------------------------------------------

enum ShellMode { interactive, script }

final class ShellLineResult {
  final CliExitCode code;
  final bool exitRequested;

  const ShellLineResult({required this.code, this.exitRequested = false});
}

const shellLineOk = ShellLineResult(code: CliExitCode.ok);

ShellLineResult reportUsageError(ShellConsole console, String message) {
  writeFailure(console, message);
  return const ShellLineResult(code: CliExitCode.usageError);
}

void writeLines(ShellConsole console, List<String> lines) {
  for (final line in lines) {
    console.writeLine(line);
  }
}

void writeMessage(ShellConsole console, String message) {
  writeLines(console, renderMessage(message, width: console.width));
}

void writeFailure(ShellConsole console, String message) {
  for (final line in renderMessage(message, width: console.width)) {
    console.writeErrorLine(line);
  }
}
