import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/history/widgets/history_table.dart';

class HistoryItemDialog extends StatelessWidget {
  final String item;
  final List<HistoryLine> lines;

  const HistoryItemDialog({super.key, required this.item, required this.lines});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(loc.history_itemTitle(item)),
      content: SizedBox(
        width: ViewSettings.detailDialogWidth,
        height: ViewSettings.detailDialogHeight,
        child: HistoryTable(lines: lines),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_close))],
    );
  }
}
