import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/month_axis_title.dart';

class NetWorthSection extends StatelessWidget {
  const NetWorthSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final netWorth = controller.netWorth;
    final trend = controller.netWorthTrend;

    return SectionCard(
      icon: Icons.account_balance_outlined,
      title: loc.dashboard_netWorth,
      trailing: Money.formatCurrency(netWorth.totalCents),
      color: cs.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.summaryValueGap,
        children: [
          Row(
            spacing: ViewSettings.toolbarSpacing,
            children: [
              SummaryTile(
                icon: Icons.account_balance_wallet_outlined,
                label: loc.accounts_onBudgetSection,
                cents: netWorth.onBudgetCents,
                color: cs.surfaceContainerLow,
              ),
              SummaryTile(
                icon: Icons.savings_outlined,
                label: loc.accounts_offBudgetSection,
                cents: netWorth.offBudgetCents,
                color: cs.surfaceContainerLow,
              ),
            ],
          ),
          SizedBox(
            height: ViewSettings.netWorthChartHeight,
            child: LineChart(
              LineChartData(
                minX: 1,
                maxX: BudgetMonth.monthsInYear.toDouble(),
                lineBarsData: [
                  if (trend.isNotEmpty)
                    LineChartBarData(
                      spots: [
                        for (final point in trend)
                          FlSpot(point.month.month.toDouble(), point.netWorth.totalCents / Money.centsPerUnit),
                      ],
                      color: cs.primary,
                      barWidth: ViewSettings.chartLineWidth,
                    ),
                ],
                gridData: const FlGridData(drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: monthTitlesData(context, controller.year),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    getTooltipColor: (_) => cs.inverseSurface,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        LineTooltipItem(
                          Money.formatCurrency((spot.y * Money.centsPerUnit).round()),
                          TextStyle(color: cs.onInverseSurface, fontSize: ViewSettings.chartLabelFontSize),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Text(
            loc.dashboard_netWorthLegend,
            style: TextStyle(fontSize: ViewSettings.chartLabelFontSize, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
