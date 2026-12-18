import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/month_axis_title.dart';

class SavingsRateSection extends StatelessWidget {
  static const int _percentFactor = 100;

  final bool fill;

  const SavingsRateSection({super.key, this.fill = false});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final rate = controller.savingsRate;
    final rates = controller.monthlySavingsRates;

    return SectionCard(
      icon: Icons.percent,
      title: loc.dashboard_savingsRate,
      trailing: rate == null ? loc.dashboard_noIncome : loc.budget_percent((rate * _percentFactor).round()),
      color: cs.surfaceContainerLowest,
      expandChild: fill,
      child: SizedBox(
        height: fill ? null : ViewSettings.savingsChartHeight,
        child: LineChart(
          LineChartData(
            minX: 1,
            maxX: BudgetMonth.monthsInYear.toDouble(),
            lineBarsData: [
              if (rates.isNotEmpty)
                LineChartBarData(
                  spots: [for (final rate in rates) FlSpot(rate.month.toDouble(), rate.rate * _percentFactor)],
                  color: cs.primary,
                  barWidth: ViewSettings.chartLineWidth,
                ),
            ],
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: monthTitlesData(context, controller.year),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => cs.inverseSurface,
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    LineTooltipItem(
                      loc.budget_percent(spot.y.round()),
                      TextStyle(color: cs.onInverseSurface, fontSize: ViewSettings.chartLabelFontSize),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
