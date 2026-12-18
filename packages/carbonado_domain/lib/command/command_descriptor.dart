import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';

// ---------------------------------------------------------------------------
// Command descriptor
// ---------------------------------------------------------------------------

typedef CommandHandler = Future<OpResult<CommandOutput>> Function(CommandArgs args, CommandContext context);

typedef CommandDestructiveCheck = bool Function(CommandArgs args);

final class CommandDescriptor {
  final String id;
  final String description;
  final List<CommandParam> params;
  final CommandGates gates;
  final CommandDestructiveCheck? destructiveWhen;
  final CommandHandler handler;

  const CommandDescriptor({
    required this.id,
    required this.description,
    required this.handler,
    this.params = const [],
    this.gates = CommandGates.none,
    this.destructiveWhen,
  });

  bool get canBeDestructive => destructiveWhen != null;

  bool isDestructiveFor(CommandArgs args) => destructiveWhen?.call(args) ?? false;

  CommandDescriptor withGates(CommandGates extra) => CommandDescriptor(
    id: id,
    description: description,
    handler: handler,
    params: params,
    gates: extra.add(gates),
    destructiveWhen: destructiveWhen,
  );
}
