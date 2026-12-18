import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Month axis
// ---------------------------------------------------------------------------

FlTitlesData monthTitlesData(BuildContext context, int year) {
  final cs = Theme.of(context).colorScheme;

  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: const AxisTitles(),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        reservedSize: MediaQuery.textScalerOf(context).scale(ViewSettings.chartBottomReserved),
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          space: ViewSettings.chartLabelSpace,
          child: Text(
            DateFormat.MMM().format(DateTime(year, value.toInt())),
            style: TextStyle(fontSize: ViewSettings.chartLabelFontSize, color: cs.onSurfaceVariant),
          ),
        ),
      ),
    ),
  );
}
