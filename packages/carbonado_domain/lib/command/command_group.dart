import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Command group (a directory in the command tree)
// ---------------------------------------------------------------------------

final class CommandGroup {
  final String id;
  final String description;
  final CommandGates gates;
  final List<CommandGroup> groups;
  final List<CommandDescriptor> commands;

  const CommandGroup({
    required this.id,
    required this.description,
    this.gates = CommandGates.none,
    this.groups = const [],
    this.commands = const [],
  });

  CommandGroup withGates(CommandGates extra) =>
      CommandGroup(id: id, description: description, gates: extra.add(gates), groups: groups, commands: commands);

  CommandGroup mergeWith(CommandGroup other) {
    if (other.id != id) throw StateError(CommandStrings.cannotMergeGroup(other.id, id));

    return CommandGroup(
      id: id,
      description: description,
      gates: gates,
      groups: mergeGroups(groups, other.groups.map((group) => group.withGates(other.gates))),
      commands: [...commands, ...other.commands.map((command) => command.withGates(other.gates))],
    );
  }
}

List<CommandGroup> mergeGroups(List<CommandGroup> target, Iterable<CommandGroup> incoming) {
  final merged = [...target];
  for (final group in incoming) {
    final index = merged.indexWhere((existing) => existing.id == group.id);
    if (index == -1) {
      merged.add(group);
    } else {
      merged[index] = merged[index].mergeWith(group);
    }
  }
  return merged;
}
