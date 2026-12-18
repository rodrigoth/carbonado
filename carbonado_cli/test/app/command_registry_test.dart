import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';
import 'package:test/test.dart';

Future<OpResult<CommandOutput>> _noop(CommandArgs args, CommandContext context) async =>
    OpResult.okData(const MessageOutput('ok'));

final class _Access implements CommandAccess {
  final Set<String> options;

  _Access(this.options);

  @override
  bool hasOption(String optionId) => options.contains(optionId);

  @override
  bool get hasOpenConfig => true;
}

CommandRegistry _registry({List<CommandGroup> extra = const []}) {
  return CommandRegistry.build(
    core: [
      CommandGroup(
        id: 'zeta',
        description: 'Zeta',
        commands: [CommandDescriptor(id: 'run', description: 'Run', handler: _noop)],
      ),
      CommandGroup(
        id: 'alpha',
        description: 'Alpha',
        gates: const CommandGates(optionIds: {'alpha.show'}),
        groups: [
          CommandGroup(
            id: 'inner',
            description: 'Inner',
            commands: [CommandDescriptor(id: 'work', description: 'Work', handler: _noop)],
          ),
        ],
      ),
      CommandGroup(
        id: 'empty',
        description: 'Empty',
        groups: [CommandGroup(id: 'nothing', description: 'Nothing')],
      ),
      CommandGroup(id: 'b-cmd', description: 'unused'),
    ],
    extra: extra,
  );
}

List<String> _names(List<CommandNode> nodes) => nodes.map((node) => node.path.toString()).toList();

void main() {
  group('CommandRegistry.list', () {
    test('lists directories first, then commands, each alphabetically', () {
      final registry = CommandRegistry.build(
        core: [
          CommandGroup(
            id: 'zeta',
            description: 'Zeta',
            commands: [CommandDescriptor(id: 'run', description: 'Run', handler: _noop)],
          ),
          CommandGroup(
            id: 'alpha',
            description: 'Alpha',
            commands: [CommandDescriptor(id: 'work', description: 'Work', handler: _noop)],
          ),
          CommandGroup(
            id: 'root-b',
            description: 'b',
            commands: [CommandDescriptor(id: 'b-cmd', description: 'b', handler: _noop)],
          ),
        ],
        extra: const [],
      );

      final names = _names(registry.list(CommandPath.root, _Access({})));

      expect(names, ['/alpha', '/root-b', '/zeta']);
    });

    test('hides a directory whose option is missing', () {
      final names = _names(_registry().list(CommandPath.root, _Access({})));

      expect(names, ['/zeta']);
    });

    test('shows a gated directory once its option is enabled', () {
      final names = _names(_registry().list(CommandPath.root, _Access({'alpha.show'})));

      expect(names, ['/alpha', '/zeta']);
    });

    test('hides directories that contain no visible command', () {
      final names = _names(_registry().list(CommandPath.root, _Access({'alpha.show'})));

      expect(names, isNot(contains('/empty')));
      expect(names, isNot(contains('/b-cmd')));
    });

    test('a gated directory hides everything inside it', () {
      final names = _names(_registry().list(CommandPath(['alpha']), _Access({})));

      expect(names, isEmpty);
    });

    test('merges extra directories into a core directory', () {
      final registry = _registry(
        extra: [
          CommandGroup(
            id: 'zeta',
            description: 'extra zeta',
            groups: [
              CommandGroup(
                id: 'extra',
                description: 'Extra',
                commands: [CommandDescriptor(id: 'do-it', description: 'Do it', handler: _noop)],
              ),
            ],
          ),
        ],
      );

      final names = _names(registry.list(CommandPath(['zeta']), _Access({})));

      expect(names, ['/zeta/extra', '/zeta/run']);
    });
  });

  group('CommandRegistry.find', () {
    test('returns the node with the gates of its ancestors', () {
      final node = _registry().find(CommandPath(['alpha', 'inner', 'work']));

      expect(node, isA<CommandLeafNode>());
      expect(node!.gates.optionIds, {'alpha.show'});
    });

    test('returns null for an unknown path', () {
      expect(_registry().find(CommandPath(['nope'])), isNull);
    });
  });
}
