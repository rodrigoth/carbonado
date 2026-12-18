import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';

// ---------------------------------------------------------------------------
// /tokens
// ---------------------------------------------------------------------------

CommandGroup buildTokensGroup({required AgentTokenService tokens, required LoginService login}) {
  return CommandGroup(
    id: 'tokens',
    description: CliStrings.tokensGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'create',
        description: CliStrings.tokensCreateDescription,
        params: const [CommandParam.text(name: 'name', description: CliStrings.paramTokenName)],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused();
          final result = await tokens.create(args.text('name'));
          final created = result.data;
          if (created == null) return failureOf(result);
          return OpResult.okData(
            FieldsOutput([
              CommandField(label: CliStrings.columnName, value: created.name),
              CommandField(label: CliStrings.columnId, value: created.id),
              CommandField(label: CliStrings.tokenLabel, value: created.token),
              const CommandField(label: '', value: CliStrings.tokenShownOnce),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'list',
        description: CliStrings.tokensListDescription,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused();
          final result = tokens.list();
          final entries = result.data;
          if (entries == null) return failureOf(result);
          return OpResult.okData(
            TableOutput(
              columns: const [CliStrings.columnId, CliStrings.columnName, CliStrings.columnCreated],
              rows: [
                for (final entry in entries)
                  CommandTableRow([entry.id, entry.name, HistoryService.formatTime(entry.createdMs)]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'revoke',
        description: CliStrings.tokensRevokeDescription,
        params: const [CommandParam.text(name: 'id', description: CliStrings.paramTokenId)],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused();
          return messageResult(tokens.revoke(args.text('id')), CliStrings.tokenRevoked);
        },
      ),
    ],
  );
}

OpResult<CommandOutput> _agentRefused() =>
    const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.tokensAgentRefused);
