import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/account_performance.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/legend_item.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class PerformanceDialog extends StatelessWidget {
  final String accountName;
  final AccountPerformance performance;

  const PerformanceDialog({super.key, required this.accountName, required this.performance});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(loc.accounts_performanceTitle(accountName)),
      content: SizedBox(
        width: ViewSettings.performanceDialogWidth,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.fieldGap,
            children: [
              _buildSummary(context),
              if (performance.months.length > 1) _PerformanceChart(performance.months),
              _buildTable(context),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_close))],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final gainRate = performance.gainRate;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.toolbarSpacing,
        children: [
          SummaryTile(
            icon: Icons.account_balance_outlined,
            label: loc.accounts_performanceValue,
            cents: performance.valueCents,
          ),
          SummaryTile(icon: Icons.login, label: loc.accounts_performancePutIn, cents: performance.putInCents),
          SummaryTile(
            icon: Icons.show_chart,
            label: loc.accounts_performanceGain,
            cents: performance.gainCents,
            caption: gainRate == null ? null : Money.formatPercent(gainRate),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FlexTable(
      expand: false,
      emptyText: '',
      columns: [
        FlexColumn(loc.column_month),
        FlexColumn(loc.accounts_performanceTransfers, alignEnd: true),
        FlexColumn(loc.accounts_performanceGain, alignEnd: true),
        FlexColumn(loc.accounts_performanceValue, alignEnd: true),
      ],
      rows: [
        for (final month in performance.months.reversed)
          FlexTableRow([
            TableText(_monthLabel(month.month)),
            MoneyText(month.transfersCents),
            MoneyText(month.gainCents, colorPositive: true, colorNegative: true),
            MoneyText(month.valueCents, bold: true),
          ]),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Value and money put in per month
// ---------------------------------------------------------------------------

class _PerformanceChart extends StatelessWidget {
  static const int _maxMonthLabels = 8;

  final List<PerformanceMonth> months;

  const _PerformanceChart(this.months);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final lineLabels = [loc.accounts_performancePutIn, loc.accounts_performanceValue];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.summaryValueGap,
      children: [
        SizedBox(
          height: ViewSettings.netWorthChartHeight,
          child: LineChart(
            LineChartData(
              lineBarsData: [
                _line(cs.outline, (month) => month.putInCents),
                _line(cs.primary, (month) => month.valueCents),
              ],
              gridData: const FlGridData(drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: _titlesData(context),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  maxContentWidth: ViewSettings.chartTooltipMaxWidth,
                  getTooltipColor: (_) => cs.inverseSurface,
                  getTooltipItems: (spots) => [
                    for (final spot in spots)
                      LineTooltipItem(
                        '${lineLabels[spot.barIndex]} ${Money.formatCurrency((spot.y * Money.centsPerUnit).round())}',
                        TextStyle(color: cs.onInverseSurface, fontSize: ViewSettings.chartLabelFontSize),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: ViewSettings.categoryTileGap,
          children: [
            LegendItem(color: cs.primary, label: loc.accounts_performanceValue),
            LegendItem(color: cs.outline, label: loc.accounts_performancePutIn),
          ],
        ),
      ],
    );
  }

  LineChartBarData _line(Color color, int Function(PerformanceMonth month) centsOf) {
    return LineChartBarData(
      spots: [
        for (final (index, month) in months.indexed) FlSpot(index.toDouble(), centsOf(month) / Money.centsPerUnit),
      ],
      color: color,
      barWidth: ViewSettings.chartLineWidth,
      dotData: const FlDotData(show: false),
    );
  }

  FlTitlesData _titlesData(BuildContext context) {
    final interval = (months.length / _maxMonthLabels).ceil();

    return FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      leftTitles: const AxisTitles(),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: interval.toDouble(),
          maxIncluded: (months.length - 1) % interval == 0,
          reservedSize: MediaQuery.textScalerOf(context).scale(ViewSettings.chartBottomReserved),
          getTitlesWidget: (value, meta) => SideTitleWidget(
            meta: meta,
            space: ViewSettings.chartLabelSpace,
            fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
            child: Text(
              _monthLabel(months[value.toInt()].month),
              style: TextStyle(
                fontSize: ViewSettings.chartLabelFontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _monthLabel(BudgetMonth month) => DateFormat.yMMM().format(DateTime(month.year, month.month));
