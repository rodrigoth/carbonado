import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';
import 'package:carbonado_gui/view/import/widgets/link_dialog.dart';
import 'package:carbonado_gui/view/import/widgets/post_dialog.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class ImportContent extends StatelessWidget {
  const ImportContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ImportController>();
    final loc = AppLocalizations.of(context)!;

    if (controller.selectedAccount == null) {
      return AppPanelBar(child: Center(child: EmptyState(loc.import_noAccount)));
    }

    return AppPanelBar(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TableText(
              loc.import_rowCount(controller.lines.length),
              style: TextStyle(
                fontSize: ViewSettings.tableFontSize,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: ViewSettings.titleGap),
          Expanded(
            child: FlexTable(
              emptyText: loc.import_empty,
              columns: [
                FlexColumn(loc.column_date, width: ViewSettings.stagedDateWidth),
                FlexColumn(loc.column_payee, flex: ViewSettings.stagedPayeeFlex),
                FlexColumn(loc.column_duplicates, width: ViewSettings.stagedDuplicateWidth),
                FlexColumn(loc.column_amount, alignEnd: true, width: ViewSettings.stagedAmountWidth),
                const FlexColumn('', alignEnd: true, width: ViewSettings.stagedActionsWidth),
              ],
              rows: [
                for (final line in controller.lines)
                  FlexTableRow([
                    TableText(DayDate.formatFr(line.row.dateMs)),
                    _PayeeCell(line),
                    _DuplicateCell(line),
                    MoneyText(line.row.amountCents, colorPositive: true),
                    _RowActions(line),
                  ], onTap: () => _showPostDialog(context, line)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showPostDialog(BuildContext context, StagedLine line) {
  showFormDialog(
    context,
    dialog: PostDialog(controller: context.read<ImportController>(), line: line),
    successMessage: AppLocalizations.of(context)!.import_posted,
  );
}

void _showLinkDialog(BuildContext context, StagedLine line) {
  showFormDialog(
    context,
    dialog: LinkDialog(controller: context.read<ImportController>(), line: line),
    successMessage: AppLocalizations.of(context)!.import_linked,
  );
}

// ---------------------------------------------------------------------------
// Payee cell with the notes below
// ---------------------------------------------------------------------------

class _PayeeCell extends StatelessWidget {
  final StagedLine line;

  const _PayeeCell(this.line);

  @override
  Widget build(BuildContext context) {
    final row = line.row;

    return Tooltip(
      message: [row.payee, row.notes].where((text) => text.isNotEmpty).join('\n'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TableText(row.payee),
          if (row.notes.isNotEmpty)
            TableText(
              row.notes,
              style: TextStyle(
                fontSize: ViewSettings.tableHeaderFontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Duplicate cell
// ---------------------------------------------------------------------------

class _DuplicateCell extends StatelessWidget {
  final StagedLine line;

  const _DuplicateCell(this.line);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final match = line.match;
    if (match == null) return const SizedBox.shrink();

    return Tooltip(
      message: loc.import_duplicateOf(DayDate.formatFr(match.dateOccurred), match.payee),
      child: StatusPill(loc.import_possibleDuplicate, warning: true),
    );
  }
}

// ---------------------------------------------------------------------------
// Row actions
// ---------------------------------------------------------------------------

class _RowActions extends StatelessWidget {
  final StagedLine line;

  const _RowActions(this.line);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return RowActions([
      RowAction(icon: Icons.check, tooltip: loc.import_post, onPressed: () => _showPostDialog(context, line)),
      RowAction(icon: Icons.link, tooltip: loc.import_link, onPressed: () => _showLinkDialog(context, line)),
      RowAction(icon: Icons.block, tooltip: loc.import_discard, onPressed: () => _onDiscardPressed(context)),
    ]);
  }

  Future<void> _onDiscardPressed(BuildContext context) async {
    final controller = context.read<ImportController>();
    final loc = AppLocalizations.of(context)!;
    final choice = await showDialog<_DiscardChoice>(
      context: context,
      builder: (_) => _DiscardDialog(duplicateCount: controller.duplicateCount),
    );
    if (!context.mounted || choice == null) return;

    switch (choice) {
      case _DiscardChoice.row:
        showOpResult(context, controller.discard(line), successMessage: loc.import_discarded);
      case _DiscardChoice.duplicates:
        final result = controller.discardDuplicates();
        final count = result.data;
        showOpResult(context, result, successMessage: count == null ? null : loc.import_discardedAll(count));
    }
  }
}

// ---------------------------------------------------------------------------
// Discard dialog
// ---------------------------------------------------------------------------

enum _DiscardChoice { row, duplicates }

class _DiscardDialog extends StatelessWidget {
  final int duplicateCount;

  const _DiscardDialog({required this.duplicateCount});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(loc.import_discard),
      content: Text(loc.import_discardConfirm),
      actions: [
        if (duplicateCount > 0)
          TextButton(
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            onPressed: () => Navigator.pop(context, _DiscardChoice.duplicates),
            child: Text(loc.import_discardDuplicates(duplicateCount)),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _DiscardChoice.row), child: Text(loc.import_discard)),
      ],
    );
  }
}
