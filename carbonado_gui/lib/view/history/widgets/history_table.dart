import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class HistoryTable extends StatefulWidget {
  final List<HistoryLine> lines;
  final ValueChanged<HistoryLine>? onLineTap;
  final ValueChanged<HistoryLine>? onDiscard;

  const HistoryTable({super.key, required this.lines, this.onLineTap, this.onDiscard});

  @override
  State<HistoryTable> createState() => _HistoryTableState();
}

class _HistoryTableState extends State<HistoryTable> {
  int? _discardFrom;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final onTap = widget.onLineTap;
    final onDiscard = widget.onDiscard;

    return FlexTable(
      emptyText: loc.history_empty,
      columns: [
        FlexColumn(loc.column_when, flex: 2),
        FlexColumn(loc.column_who),
        FlexColumn(loc.column_what, flex: 8),
        if (onDiscard != null) const FlexColumn('', alignEnd: true, width: ViewSettings.historyActionsWidth),
      ],
      rows: [
        for (final line in widget.lines)
          FlexTableRow(
            [
              TableText(historyWhenLabel(loc, line.changedMs)),
              StatusPill(
                changeSourceLabel(loc, line.source.name),
                icon: line.source == ChangeSource.agent ? Icons.smart_toy_outlined : Icons.person_outline,
                highlighted: line.source == ChangeSource.agent,
              ),
              Tooltip(message: line.text, child: TableText(line.text)),
              if (onDiscard != null) _buildDiscard(loc, line, onDiscard),
            ],
            onTap: onTap == null ? null : () => onTap(line),
            color: onDiscard == null ? null : _rowColor(context, line),
          ),
      ],
    );
  }

  Widget _buildDiscard(AppLocalizations loc, HistoryLine line, ValueChanged<HistoryLine> onDiscard) {
    if (!line.canDiscard) return const SizedBox.shrink();

    return MouseRegion(
      onEnter: (_) => setState(() => _discardFrom = line.blockIndex),
      onExit: (_) => setState(() => _discardFrom = null),
      child: RowAction(icon: Icons.undo, tooltip: loc.history_discardTooltip, onPressed: () => onDiscard(line)),
    );
  }

  Color? _rowColor(BuildContext context, HistoryLine line) {
    if (!line.canDiscard) return null;

    final cs = Theme.of(context).colorScheme;
    final from = _discardFrom;
    return from != null && line.blockIndex >= from
        ? cs.errorContainer.withValues(alpha: ViewSettings.discardedRowAlpha)
        : cs.primaryContainer.withValues(alpha: ViewSettings.unsyncedRowAlpha);
  }
}
