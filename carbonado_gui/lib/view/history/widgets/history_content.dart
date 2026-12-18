import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_gui/view/history/history_controller.dart';
import 'package:carbonado_gui/view/history/widgets/history_item_dialog.dart';
import 'package:carbonado_gui/view/history/widgets/history_table.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class HistoryContent extends StatelessWidget {
  const HistoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HistoryController>();

    return AppPanelBar(
      child: HistoryTable(
        lines: controller.lines,
        onLineTap: (line) => _onLinePressed(context, controller, line),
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
}
