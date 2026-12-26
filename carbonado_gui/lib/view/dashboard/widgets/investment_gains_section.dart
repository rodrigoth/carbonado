import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment_gains.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/month_axis_title.dart';

class InvestmentGainsSection extends StatelessWidget {
  const InvestmentGainsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final gains = controller.investmentGains;

    return SectionCard(
      icon: Icons.trending_up,
      title: loc.dashboard_investmentGains,
      trailing: Money.formatCurrency(gains.totalCents),
      color: cs.surfaceContainerLowest,
      child: SizedBox(
        height: ViewSettings.investmentGainsChartHeight,
        child: BarChart(
          BarChartData(
            barGroups: [
              for (var month = 1; month <= BudgetMonth.monthsInYear; month++) _group(month, gains.centsAt(month)),
            ],
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: [HorizontalLine(y: 0, color: cs.outline, strokeWidth: ViewSettings.chartZeroLineWidth)],
            ),
            titlesData: monthTitlesData(context, controller.year),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                maxContentWidth: ViewSettings.chartTooltipMaxWidth,
                getTooltipColor: (_) => cs.inverseSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) => _tooltip(cs, gains, group.x),
              ),
            ),
          ),
        ),
      ),
    );
  }

  BarChartGroupData _group(int month, int cents) {
    const radius = Radius.circular(ViewSettings.trendBarRadius);

    return BarChartGroupData(
      x: month,
      barRods: [
        BarChartRodData(
          toY: cents / Money.centsPerUnit,
          color: cents < 0 ? StatusColors.negative : StatusColors.positive,
          width: ViewSettings.investmentGainBarWidth,
          borderRadius: cents < 0
              ? const BorderRadius.vertical(bottom: radius)
              : const BorderRadius.vertical(top: radius),
        ),
      ],
    );
  }

  BarTooltipItem _tooltip(ColorScheme cs, InvestmentGains gains, int month) {
    return BarTooltipItem(
      Money.formatCurrency(gains.centsAt(month)),
      TextStyle(
        color: cs.onInverseSurface,
        fontSize: ViewSettings.chartLabelFontSize,
        fontWeight: FontWeight.bold,
      ),
      children: [
        for (final account in gains.accounts)
          if (account.centsAt(month) != 0)
            TextSpan(
              text: '\n${account.accountName} ${Money.formatCurrency(account.centsAt(month))}',
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
      ],
    );
  }
}
