import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';

// ---------------------------------------------------------------------------
// Command registry
// ---------------------------------------------------------------------------

final class CommandRegistry {
  final CommandTree _tree;

  CommandRegistry._(this._tree);

  factory CommandRegistry.build({
    required List<CommandGroup> core,
    List<CommandGroup> extra = const [],
  }) {
    return CommandRegistry._(CommandTree.build(core: core, extra: extra));
  }

  CommandNode? find(CommandPath path) => _tree.find(path);

  CommandNode? findVisible(CommandPath path, CommandAccess access) {
    final node = find(path);
    if (node == null || node.gates.check(access).isHidden) return null;
    if (node is GroupNode && !path.isRoot && !_hasVisibleCommand(path, access)) return null;
    return node;
  }

  List<CommandNode> list(CommandPath path, CommandAccess access) {
    final visible = _tree.children(path, access).where((node) {
      return node is CommandLeafNode || _hasVisibleCommand(node.path, access);
    });
    final groups = visible.whereType<GroupNode>().toList()..sort(_byName);
    final commands = visible.whereType<CommandLeafNode>().toList()..sort(_byName);
    return [...groups, ...commands];
  }

  bool _hasVisibleCommand(CommandPath path, CommandAccess access) {
    for (final node in _tree.children(path, access)) {
      if (node is CommandLeafNode) return true;
      if (_hasVisibleCommand(node.path, access)) return true;
    }
    return false;
  }

  int _byName(CommandNode a, CommandNode b) => a.path.segments.last.compareTo(b.path.segments.last);
}
