import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/year_overview.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class YearTotalsSection extends StatelessWidget {
  final YearOverview overview;

  const YearTotalsSection({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return SectionCard(
      icon: Icons.calendar_today_outlined,
      title: loc.dashboard_yearTotals,
      trailing: '${overview.year}',
      color: cs.surfaceContainerLowest,
      child: Row(
        spacing: ViewSettings.toolbarSpacing,
        children: [
          _buildTile(context, Icons.south_west, loc.budget_income, CategoryType.income),
          _buildTile(context, Icons.north_east, loc.budget_expenses, CategoryType.expense),
          _buildTile(context, Icons.savings_outlined, loc.budget_savings, CategoryType.saving),
          _buildTile(context, Icons.credit_card_outlined, loc.budget_debt, CategoryType.debt),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context, IconData icon, String label, CategoryType type) {
    final totals = overview.totals(type);

    return SummaryTile(
      icon: icon,
      label: label,
      cents: totals.realCents,
      caption: AppLocalizations.of(context)!.dashboard_planned(Money.formatCurrency(totals.plannedCents)),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
    );
  }
}
