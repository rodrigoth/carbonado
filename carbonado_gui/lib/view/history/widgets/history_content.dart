import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_gui/view/history/history_controller.dart';
import 'package:carbonado_gui/view/history/widgets/history_item_dialog.dart';
import 'package:carbonado_gui/view/history/widgets/history_table.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class HistoryContent extends StatelessWidget {
  static const String _paragraphSeparator = '\n\n';

  const HistoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HistoryController>();

    return AppPanelBar(
      child: HistoryTable(
        lines: controller.lines,
        onLineTap: (line) => _onLinePressed(context, controller, line),
        onDiscard: (line) => _onDiscardPressed(context, controller, line),
      ),
    );
  }

  void _onLinePressed(BuildContext context, HistoryController controller, HistoryLine line) {
    final result = controller.itemLines(line.rowId);
    final lines = result.data;
    if (lines == null) {
      showOpResult(context, result);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (_) => HistoryItemDialog(item: line.item, lines: lines),
    );
  }

  Future<void> _onDiscardPressed(BuildContext context, HistoryController controller, HistoryLine line) async {
    final loc = AppLocalizations.of(context)!;
    final count = controller.discardCount(line);
    final confirmed = await showConfirmDialog(
      context,
      title: loc.history_discardTitle(count),
      message: [
        loc.history_discardMessage,
        if (count > controller.shownDiscardCount(line)) loc.history_discardHidden,
        loc.history_discardImported,
      ].join(_paragraphSeparator),
      confirmLabel: loc.history_discardConfirm,
    );
    if (!confirmed || !context.mounted) return;

    final result = await controller.discard(line);
    if (!context.mounted) return;
    showOpResult(context, result, successMessage: loc.history_discardDone(count));
  }
}
