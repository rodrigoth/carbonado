import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/dto/month_trend.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/month_axis_title.dart';
import 'package:carbonado_ui/theme/status_colors.dart';

class MonthlyTrendSection extends StatelessWidget {
  const MonthlyTrendSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return SectionCard(
      icon: Icons.bar_chart,
      title: loc.dashboard_monthlyTrend,
      trailing: loc.dashboard_trendLegend,
      color: cs.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.summaryValueGap,
        children: [
          SizedBox(
            height: ViewSettings.trendChartHeight,
            child: BarChart(
              BarChartData(
                barGroups: [for (final trend in controller.trend) _group(cs, trend)],
                gridData: const FlGridData(drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: monthTitlesData(context, controller.year),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => cs.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                      Money.formatCurrency((rod.toY * Money.centsPerUnit).round()),
                      TextStyle(color: cs.onInverseSurface, fontSize: ViewSettings.chartLabelFontSize),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Wrap(
            spacing: ViewSettings.categoryTileGap,
            children: [
              _LegendItem(color: StatusColors.positive, label: loc.budget_income),
              _LegendItem(color: StatusColors.negative, label: loc.budget_expenses),
              _LegendItem(color: StatusColors.warning, label: loc.budget_debt),
              _LegendItem(color: cs.primary, label: loc.budget_savings),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _group(ColorScheme cs, MonthTrend trend) {
    return BarChartGroupData(
      x: trend.month,
      barsSpace: ViewSettings.trendBarsSpace,
      barRods: [
        _rod(trend.incomeCents, StatusColors.positive, isPlanned: trend.isPlanned),
        _rod(trend.expenseCents, StatusColors.negative, isPlanned: trend.isPlanned),
        _rod(trend.debtCents, StatusColors.warning, isPlanned: trend.isPlanned),
        _rod(trend.savingCents, cs.primary, isPlanned: trend.isPlanned),
      ],
    );
  }

  BarChartRodData _rod(int cents, Color color, {required bool isPlanned}) {
    return BarChartRodData(
      toY: cents / Money.centsPerUnit,
      color: isPlanned ? color.withValues(alpha: ViewSettings.plannedBarAlpha) : color,
      width: ViewSettings.trendBarWidth,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(ViewSettings.trendBarRadius)),
    );
  }
}

// ---------------------------------------------------------------------------
// Legend item
// ---------------------------------------------------------------------------

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ViewSettings.summaryIconGap,
      children: [
        Container(
          width: ViewSettings.legendDotSize,
          height: ViewSettings.legendDotSize,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: ViewSettings.chartLabelFontSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
