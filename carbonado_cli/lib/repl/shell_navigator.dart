import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';

// ---------------------------------------------------------------------------
// Shell navigator
// ---------------------------------------------------------------------------

final class ShellNavigator {
  final CommandRegistry registry;
  final CommandAccess access;

  CommandPath _cwd = CommandPath.root;
  CommandPath? _previous;

  ShellNavigator({required this.registry, required this.access});

  CommandPath get cwd => _cwd;

  CommandPath? get previous => _previous;

  bool isDirectory(CommandPath path) => registry.findVisible(path, access) is GroupNode;

  void changeTo(CommandPath path) {
    _previous = _cwd;
    _cwd = path;
  }

  CommandPath? moveToVisibleParent() {
    final hidden = _cwd;
    while (!_cwd.isRoot && !isDirectory(_cwd)) {
      _cwd = _cwd.parent;
    }
    return _cwd == hidden ? null : hidden;
  }
}
