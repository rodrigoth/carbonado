import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/labels.dart';

class HistoryTable extends StatelessWidget {
  final List<HistoryLine> lines;
  final ValueChanged<HistoryLine>? onLineTap;

  const HistoryTable({super.key, required this.lines, this.onLineTap});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final onTap = onLineTap;

    return FlexTable(
      emptyText: loc.history_empty,
      columns: [
        FlexColumn(loc.column_when, flex: 2),
        FlexColumn(loc.column_who),
        FlexColumn(loc.column_what, flex: 8),
      ],
      rows: [
        for (final line in lines)
          FlexTableRow(
            [
              TableText(historyWhenLabel(loc, line.changedMs)),
              StatusPill(
                changeSourceLabel(loc, line.source.name),
                icon: line.source == ChangeSource.agent ? Icons.smart_toy_outlined : Icons.person_outline,
                highlighted: line.source == ChangeSource.agent,
              ),
              Tooltip(message: line.text, child: TableText(line.text)),
            ],
            onTap: onTap == null ? null : () => onTap(line),
          ),
      ],
    );
  }
}
