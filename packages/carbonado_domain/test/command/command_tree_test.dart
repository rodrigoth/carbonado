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
  final bool openConfig;

  _Access(this.options, {this.openConfig = false});

  @override
  bool hasOption(String optionId) => options.contains(optionId);

  @override
  bool get hasOpenConfig => openConfig;
}

List<String> _childPaths(CommandTree tree, CommandPath path, CommandAccess access) =>
    tree.children(path, access).map((node) => node.path.toString()).toList();

CommandTree _buildTree({List<CommandGroup>? extra}) {
  final core = [
    CommandGroup(
      id: 'accounts',
      description: 'Accounts',
      gates: const CommandGates(optionIds: {'acc.show'}),
      commands: [CommandDescriptor(id: 'list', description: 'List', handler: _noop)],
    ),
    CommandGroup(
      id: 'budget',
      description: 'Budget',
      gates: const CommandGates(requiresOpenConfig: true),
      commands: [CommandDescriptor(id: 'add-entry', description: 'Add entry', handler: _noop)],
    ),
  ];
  final extraGroups = extra ??
      [
        CommandGroup(
          id: 'accounts',
          description: 'Extra accounts',
          gates: const CommandGates(optionIds: {'sync.show'}),
          groups: [
            CommandGroup(
              id: 'sync',
              description: 'Sync',
              commands: [
                CommandDescriptor(id: 'push', description: 'Push', handler: _noop, destructiveWhen: (_) => true),
              ],
            ),
          ],
        ),
      ];
  return CommandTree.build(core: core, extra: extraGroups);
}

void main() {
  group('CommandTree visibility', () {
    test('hides a group whose option is missing', () {
      final tree = _buildTree();

      expect(_childPaths(tree, CommandPath.root, _Access({})), isEmpty);
      expect(_childPaths(tree, CommandPath.root, _Access({'acc.show'})), ['/accounts']);
    });

    test('hides a group that needs an open config until one is open', () {
      final tree = _buildTree();

      expect(_childPaths(tree, CommandPath(['budget']), _Access({})), isEmpty);
      expect(_childPaths(tree, CommandPath(['budget']), _Access({}, openConfig: true)), ['/budget/add-entry']);
    });

    test('hides a command that is not reachable from the path', () {
      final tree = _buildTree();

      expect(tree.find(CommandPath(['accounts', 'nope'])), isNull);
      expect(tree.find(CommandPath(['accounts', 'list', 'x'])), isNull);
    });
  });

  group('CommandTree group merge', () {
    test('an extra group with a core id is merged into it', () {
      final tree = _buildTree();
      final access = _Access({'acc.show', 'sync.show'});

      expect(_childPaths(tree, CommandPath(['accounts']), access), ['/accounts/sync', '/accounts/list']);
    });

    test('the extra gate does not hide core children of the merged group', () {
      final tree = _buildTree();

      expect(_childPaths(tree, CommandPath(['accounts']), _Access({'acc.show'})), ['/accounts/list']);
    });

    test('merged commands inherit the gates of both groups', () {
      final tree = _buildTree();
      final node = tree.find(CommandPath(['accounts', 'sync', 'push']));

      expect(node, isA<CommandLeafNode>());
      expect(node!.gates.optionIds, {'acc.show', 'sync.show'});
    });

    test('a core child keeps only the core gates', () {
      final tree = _buildTree();
      final node = tree.find(CommandPath(['accounts', 'list']));

      expect(node, isA<CommandLeafNode>());
      expect(node!.gates.optionIds, {'acc.show'});
    });
  });

  group('CommandTree build validation', () {
    test('rejects an invalid command name', () {
      expect(
        () => _buildTree(
          extra: [
            CommandGroup(
              id: 'x',
              description: 'x',
              commands: [CommandDescriptor(id: 'Bad_Name', description: 'b', handler: _noop)],
            ),
          ],
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a command that duplicates a core command in the same group', () {
      expect(
        () => _buildTree(
          extra: [
            CommandGroup(
              id: 'accounts',
              description: 'd',
              commands: [CommandDescriptor(id: 'list', description: 'd', handler: _noop)],
            ),
          ],
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
