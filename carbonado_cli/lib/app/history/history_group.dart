import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/dto/history_line.dart';

// ---------------------------------------------------------------------------
// /history
// ---------------------------------------------------------------------------

CommandGroup buildHistoryGroup({required HistoryService history}) {
  return CommandGroup(
    id: 'history',
    description: CliStrings.historyGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'list',
        description: CliStrings.historyListDescription,
        params: [
          CommandParam.choice(
            name: 'source',
            description: CliStrings.paramSource,
            choices: HistoryService.sources,
            isRequired: false,
          ),
          CommandParam.choice(
            name: 'table',
            description: CliStrings.paramTable,
            choices: HistoryService.tables,
            isRequired: false,
          ),
          const CommandParam.integer(name: 'limit', description: CliStrings.paramLimit, isRequired: false),
        ],
        handler: (args, context) async {
          final result = history.list(
            source: args.optionalText('source'),
            table: args.optionalText('table'),
            limit: args.optionalInteger('limit') ?? HistoryService.defaultLimit,
          );
          final lines = result.data;
          if (lines == null) {
            return failureOf(result);
          }
          return OpResult.okData(historyTable(lines));
        },
      ),
      CommandDescriptor(
        id: 'item',
        description: CliStrings.historyItemDescription,
        params: const [CommandParam.text(name: 'id', description: CliStrings.paramItemId)],
        handler: (args, context) async {
          final result = history.item(args.text('id'));
          final lines = result.data;
          if (lines == null) {
            return failureOf(result);
          }
          return OpResult.okData(historyTable(lines));
        },
      ),
    ],
  );
}

TableOutput historyTable(List<HistoryLine> lines) {
  return TableOutput(
    columns: const [CliStrings.columnWhen, CliStrings.columnWho, CliStrings.columnId, CliStrings.columnWhat],
    rows: [
      for (final line in lines)
        CommandTableRow([
          HistoryService.formatTime(line.changedMs),
          line.source.name,
          shortId(line.rowId),
          line.text,
        ]),
    ],
  );
}

String shortId(String id) => HistoryService.shortId(id);
