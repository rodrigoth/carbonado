import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Command tree
// ---------------------------------------------------------------------------

sealed class CommandNode {
  final CommandPath path;
  final CommandGates gates;

  const CommandNode({required this.path, required this.gates});
}

final class GroupNode extends CommandNode {
  final CommandGroup group;

  const GroupNode({required super.path, required super.gates, required this.group});
}

final class CommandLeafNode extends CommandNode {
  final CommandDescriptor command;

  const CommandLeafNode({required super.path, required super.gates, required this.command});
}

final class CommandTree {
  final CommandGroup _root;

  CommandTree._(this._root);

  factory CommandTree.build({
    required List<CommandGroup> core,
    List<CommandGroup> extra = const [],
  }) {
    final root = CommandGroup(id: '', description: '', groups: mergeGroups(core, extra));
    _validate(root);
    return CommandTree._(root);
  }

  CommandNode? find(CommandPath path) {
    var group = _root;
    var gates = _root.gates;
    for (var index = 0; index < path.segments.length; index++) {
      final segment = path.segments[index];
      final isLast = index == path.segments.length - 1;
      if (isLast) {
        final command = group.commands.where((entry) => entry.id == segment).firstOrNull;
        if (command != null) {
          return CommandLeafNode(path: path, gates: gates.add(command.gates), command: command);
        }
      }
      final subGroup = group.groups.where((entry) => entry.id == segment).firstOrNull;
      if (subGroup == null) return null;
      group = subGroup;
      gates = gates.add(group.gates);
    }
    return GroupNode(path: path, gates: gates, group: group);
  }

  List<CommandNode> children(CommandPath path, CommandAccess access) {
    final node = find(path);
    if (node is! GroupNode || node.gates.check(access).isHidden) return const [];

    final entries = <CommandNode>[
      for (final group in node.group.groups)
        GroupNode(path: path.child(group.id), gates: node.gates.add(group.gates), group: group),
      for (final command in node.group.commands)
        CommandLeafNode(path: path.child(command.id), gates: node.gates.add(command.gates), command: command),
    ];
    return entries.where((entry) => !entry.gates.check(access).isHidden).toList(growable: false);
  }

  static void _validate(CommandGroup group) {
    final names = <String>{};
    for (final name in [
      ...group.groups.map((subGroup) => subGroup.id),
      ...group.commands.map((command) => command.id),
    ]) {
      if (!isValidCommandName(name)) throw StateError(CommandStrings.invalidCommandName(name, group.id));
      if (!names.add(name)) throw StateError(CommandStrings.duplicateCommandName(name, group.id));
    }
    for (final subGroup in group.groups) {
      _validate(subGroup);
    }
  }
}
