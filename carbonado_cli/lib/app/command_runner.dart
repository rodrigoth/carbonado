import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_args_binder.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/command/command_tree.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Result and confirmation types
// ---------------------------------------------------------------------------

enum CommandRunStatus { ok, failed, usageError, preconditionFailed, cancelled }

final class CommandRunResult {
  final CommandRunStatus status;
  final CommandOutput? output;
  final String? message;

  const CommandRunResult({required this.status, this.output, this.message});
}

abstract interface class CommandConfirmation {
  Future<bool> confirm(CommandDescriptor command);
}

// ---------------------------------------------------------------------------
// Command runner
// ---------------------------------------------------------------------------

final class CommandRunner {
  final CommandRegistry registry;
  final CommandAccess access;
  final CommandContext context;
  final LogService log;

  const CommandRunner({required this.registry, required this.access, required this.context, required this.log});

  Future<CommandRunResult> run(CommandPath path, List<RawArgument> arguments, CommandConfirmation confirmation) async {
    switch (registry.find(path)) {
      case CommandLeafNode(:final command, :final gates):
        return _runCommand(path, command, gates, arguments, confirmation);
      case GroupNode() when registry.findVisible(path, access) != null:
        return _usageError(CliStrings.isDirectory(path));
      case GroupNode() || null:
        return _usageError(CliStrings.commandNotFound(path));
    }
  }

  Future<CommandRunResult> _runCommand(
    CommandPath path,
    CommandDescriptor command,
    CommandGates gates,
    List<RawArgument> arguments,
    CommandConfirmation confirmation,
  ) async {
    switch (gates.check(access)) {
      case CommandGateCheck.allowed:
        break;
      case CommandGateCheck.missingOption:
        return _usageError(CliStrings.commandNotFound(path));
      case CommandGateCheck.noConfig:
        return _preconditionFailed(CliStrings.noConfigOpen);
    }

    final bound = bindCommandArgs(command.params, arguments);
    final args = bound.data;
    if (!bound.ok || args == null) {
      return _usageError(bound.message ?? CliStrings.invalidArguments);
    }

    if (command.isDestructiveFor(args) && !await confirmation.confirm(command)) {
      return const CommandRunResult(status: CommandRunStatus.cancelled, message: CliStrings.cancelled);
    }

    return _execute(path, command, args);
  }

  Future<CommandRunResult> _execute(CommandPath path, CommandDescriptor command, CommandArgs args) async {
    try {
      final result = await command.handler(args, context);
      if (result.ok) {
        return CommandRunResult(status: CommandRunStatus.ok, output: result.data);
      }
      final message = result.message ?? CliStrings.commandFailed;
      log.error('Command $path failed (${result.code?.name}): $message');
      return CommandRunResult(
        status: result.code == OpErrorCode.notAllowed ? CommandRunStatus.preconditionFailed : CommandRunStatus.failed,
        message: message,
      );
    } catch (error, stackTrace) {
      log.error('Command $path threw: $error\n$stackTrace');
      return const CommandRunResult(status: CommandRunStatus.failed, message: CliStrings.commandFailed);
    }
  }

  CommandRunResult _usageError(String message) {
    return CommandRunResult(status: CommandRunStatus.usageError, message: message);
  }

  CommandRunResult _preconditionFailed(String message) {
    return CommandRunResult(status: CommandRunStatus.preconditionFailed, message: message);
  }
}
