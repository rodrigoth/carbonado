import 'package:carbonado_cli/repl/shell_navigator.dart';
import 'package:carbonado_cli/strings/strings.dart';

// ---------------------------------------------------------------------------
// Shell prompt
// ---------------------------------------------------------------------------

const _pathSeparator = '/';

final class ShellPrompt {
  final ShellNavigator navigator;

  const ShellPrompt({
    required this.navigator,
  });

  String build() {
    final head = CliStrings.promptName;
    final location = navigator.cwd.isRoot ? '' : navigator.cwd.segments.join(_pathSeparator);
    return '${location.isEmpty ? head : '$head $location'}${CliStrings.promptEnd}';
  }
}
