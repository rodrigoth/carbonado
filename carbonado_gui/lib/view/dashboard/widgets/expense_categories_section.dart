import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';

class ExpenseCategoriesSection extends StatelessWidget {
  const ExpenseCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;

    return SectionCard(
      icon: Icons.north_east,
      title: loc.dashboard_expenseCategories,
      trailing: '',
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: FlexTable(
        expand: false,
        emptyText: loc.dashboard_noExpenses,
        columns: [
          FlexColumn(loc.column_category, flex: 3),
          FlexColumn(loc.column_progress, flex: 2),
          FlexColumn(loc.column_real, alignEnd: true),
          FlexColumn(loc.column_planned, alignEnd: true),
        ],
        rows: [
          for (final line in controller.topExpenses)
            FlexTableRow([
              CategoryCell(category: controller.categoryOf(line), name: line.name),
              UsageBar(
                realCents: line.realCents,
                plannedCents: line.plannedCents,
                category: controller.categoryOf(line),
                warnWhenOver: true,
              ),
              MoneyText(line.realCents),
              MoneyText(line.plannedCents),
            ], onTap: () => controller.openCategory(line)),
        ],
      ),
    );
  }
}
