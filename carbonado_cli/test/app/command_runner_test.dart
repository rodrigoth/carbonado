import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:test/test.dart';

final class _Access implements CommandAccess {
  final bool openConfig;
  final bool optionEnabled;

  _Access({this.openConfig = true, this.optionEnabled = true});

  @override
  bool hasOption(String optionId) => optionEnabled;

  @override
  bool get hasOpenConfig => openConfig;
}

final class _RecordingLog implements LogService {
  final List<String> errors = [];

  @override
  void info(String message) {}

  @override
  void warn(String message) {}

  @override
  void error(String message) => errors.add(message);
}

final class _Confirm implements CommandConfirmation {
  final bool answer;
  final List<String> asked = [];

  _Confirm(this.answer);

  @override
  Future<bool> confirm(CommandDescriptor command) async {
    asked.add(command.id);
    return answer;
  }
}

final class _Unused implements CommandProgress, CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

CommandContext _context() {
  final unused = _Unused();
  return CommandContext(progress: unused, files: unused);
}

final class _Calls {
  int count = 0;
}

CommandRunner _runner({
  required CommandAccess access,
  required _RecordingLog log,
  required _Calls calls,
  Future<OpResult<CommandOutput>> Function(CommandArgs args, CommandContext context)? failing,
}) {
  final registry = CommandRegistry.build(
    core: [
      CommandGroup(
        id: 'dir',
        description: 'Dir',
        commands: [
          CommandDescriptor(
            id: 'count-up',
            description: 'Count up',
            params: const [CommandParam.integer(name: 'count', description: 'Count')],
            handler: (args, context) async {
              calls.count += args.integer('count');
              return OpResult.okData(const MessageOutput('counted'));
            },
          ),
          CommandDescriptor(
            id: 'gated',
            description: 'Gated',
            gates: const CommandGates(requiresOpenConfig: true),
            handler: (args, context) async => OpResult.okData(const MessageOutput('gated')),
          ),
          CommandDescriptor(
            id: 'restricted',
            description: 'Restricted',
            gates: const CommandGates(optionIds: {'secret'}),
            handler: (args, context) async => OpResult.okData(const MessageOutput('restricted')),
          ),
          CommandDescriptor(
            id: 'wipe',
            description: 'Wipe',
            destructiveWhen: (_) => true,
            handler: (args, context) async {
              calls.count = -1;
              return OpResult.okData(const MessageOutput('wiped'));
            },
          ),
          CommandDescriptor(
            id: 'maybe-wipe',
            description: 'Maybe wipe',
            params: const [CommandParam.integer(name: 'target', description: 'Target', isRequired: false)],
            destructiveWhen: (args) => args.optionalInteger('target') != null,
            handler: (args, context) async => OpResult.okData(const MessageOutput('done')),
          ),
          CommandDescriptor(
            id: 'fail-service',
            description: 'Fail',
            handler: failing ??
                (args, context) async => OpResult.fail(code: OpErrorCode.serviceFailure, message: 'service busy'),
          ),
          CommandDescriptor(
            id: 'fail-precondition',
            description: 'Precondition',
            handler: (args, context) async =>
                OpResult.fail(code: OpErrorCode.notAllowed, message: 'not now'),
          ),
          CommandDescriptor(
            id: 'throws',
            description: 'Throws',
            handler: (args, context) async => throw StateError('boom'),
          ),
        ],
      ),
    ],
    extra: const [],
  );
  return CommandRunner(registry: registry, access: access, context: _context(), log: log);
}

CommandPath _path(String name) => CommandPath.root.resolve('/dir/$name');

void main() {
  late _RecordingLog log;
  late _Calls calls;

  setUp(() {
    log = _RecordingLog();
    calls = _Calls();
  });

  test('reports a missing command as a usage error', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      CommandPath.root.resolve('/nope'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.usageError);
    expect(result.message, 'No command at /nope.');
  });

  test('reports a directory as a usage error', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      CommandPath.root.resolve('/dir'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.usageError);
    expect(result.message, CliStrings.isDirectory(CommandPath.root.resolve('/dir')));
  });

  test('reports a command that needs an open config as a precondition failure', () async {
    final result = await _runner(access: _Access(openConfig: false), log: log, calls: calls).run(
      _path('gated'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.preconditionFailed);
    expect(result.message, CliStrings.noConfigOpen);
  });

  test('treats a command with a missing option as unknown', () async {
    final result = await _runner(access: _Access(optionEnabled: false), log: log, calls: calls).run(
      _path('restricted'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.usageError);
    expect(result.message, CliStrings.commandNotFound(_path('restricted')));
  });

  test('reports invalid arguments as a usage error without running the command', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('count-up'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.usageError);
    expect(result.message, 'Missing argument "count".');
    expect(calls.count, 0);
  });

  test('runs the command with bound arguments and returns its output', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('count-up'),
      const [RawArgument(value: '4')],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.ok);
    expect(result.output, isA<MessageOutput>());
    expect(calls.count, 4);
  });

  test('does not run a destructive command the user declines', () async {
    final confirm = _Confirm(false);
    final result = await _runner(access: _Access(), log: log, calls: calls).run(_path('wipe'), const [], confirm);

    expect(result.status, CommandRunStatus.cancelled);
    expect(result.message, CliStrings.cancelled);
    expect(confirm.asked, ['wipe']);
    expect(calls.count, 0);
  });

  test('runs a destructive command the user confirms', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('wipe'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.ok);
    expect(calls.count, -1);
  });

  test('asks for confirmation only when the arguments make the command destructive', () async {
    final runner = _runner(access: _Access(), log: log, calls: calls);
    final confirm = _Confirm(false);

    final listing = await runner.run(_path('maybe-wipe'), const [], confirm);
    final wiping = await runner.run(_path('maybe-wipe'), const [RawArgument(value: '2')], confirm);

    expect(listing.status, CommandRunStatus.ok);
    expect(wiping.status, CommandRunStatus.cancelled);
    expect(confirm.asked, ['maybe-wipe']);
  });

  test('maps a not-allowed failure to a precondition failure', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('fail-precondition'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.preconditionFailed);
    expect(result.message, 'not now');
  });

  test('maps another failure to a failed run and logs it', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('fail-service'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.failed);
    expect(result.message, 'service busy');
    expect(log.errors.single, contains('fail-service'));
  });

  test('turns an unexpected exception into a plain message and logs the details', () async {
    final result = await _runner(access: _Access(), log: log, calls: calls).run(
      _path('throws'),
      const [],
      _Confirm(true),
    );

    expect(result.status, CommandRunStatus.failed);
    expect(result.message, CliStrings.commandFailed);
    expect(log.errors.single, contains('boom'));
  });
}
