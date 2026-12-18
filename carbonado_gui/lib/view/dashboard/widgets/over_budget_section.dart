import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';

class OverBudgetSection extends StatelessWidget {
  const OverBudgetSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;
    final lines = controller.overBudget;

    return SectionCard(
      icon: Icons.warning_amber_outlined,
      title: loc.dashboard_overBudget,
      trailing: '${lines.length}',
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: FlexTable(
        expand: false,
        emptyText: loc.dashboard_noOverBudget,
        columns: [
          FlexColumn(loc.column_category, flex: 3),
          FlexColumn(loc.column_planned, alignEnd: true),
          FlexColumn(loc.column_real, alignEnd: true),
          FlexColumn(loc.column_over, alignEnd: true),
        ],
        rows: [
          for (final line in lines)
            FlexTableRow([
              CategoryCell(category: controller.categoryOf(line), name: line.name),
              MoneyText(line.plannedCents),
              MoneyText(line.realCents),
              MoneyText(line.remainingCents, bold: true, colorNegative: true),
            ], onTap: () => controller.openCategory(line)),
        ],
      ),
    );
  }
}
