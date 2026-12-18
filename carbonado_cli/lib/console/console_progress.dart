import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_domain/command/command_context.dart';

// ---------------------------------------------------------------------------
// Command progress
// ---------------------------------------------------------------------------

const _progressMarker = '→ ';

final class ConsoleProgress implements CommandProgress {
  final ShellConsole _console;
  int _lastLength = 0;

  ConsoleProgress(this._console);

  @override
  void report(CommandProgressStep step) {
    final done = step.done;
    final total = step.total;
    final counter = done == null || total == null ? '' : ' ($done/$total)';
    final text = '$_progressMarker${step.label}$counter';
    _console.writeInline(text.padRight(_lastLength));
    _lastLength = text.length;
  }
}
