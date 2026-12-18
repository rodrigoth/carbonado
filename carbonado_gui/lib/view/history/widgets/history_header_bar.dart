import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/history/history_controller.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class HistoryHeaderBar extends StatelessWidget {
  const HistoryHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HistoryController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.history,
      title: loc.nav_history,
      actions: (_) => [
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<String>(
            value: controller.source,
            items: controller.sourceFilters,
            labelOf: (source) =>
                source == HistoryController.allFilter ? loc.history_allSources : changeSourceLabel(loc, source),
            onChanged: controller.selectSource,
            icon: Icons.person_outline,
          ),
        ),
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<String>(
            value: controller.table,
            items: controller.tableFilters,
            labelOf: (table) =>
                table == HistoryController.allFilter ? loc.history_allItems : historyTableLabel(loc, table),
            onChanged: controller.selectTable,
            icon: Icons.filter_list,
          ),
        ),
      ],
    );
  }
}
