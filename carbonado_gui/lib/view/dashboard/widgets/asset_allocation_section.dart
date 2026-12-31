import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/asset_allocation.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/asset_class_appearance.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';

class AssetAllocationSection extends StatelessWidget {
  const AssetAllocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final allocation = context.watch<DashboardController>().assetAllocation;

    return SectionCard(
      icon: Icons.pie_chart_outline,
      title: loc.dashboard_assetAllocation,
      trailing: '',
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: allocation.lines.isEmpty
          ? EmptyState(loc.dashboard_noAllocation)
          : _AllocationBody(allocation),
    );
  }
}

// ---------------------------------------------------------------------------
// Chart and table that share the class under the pointer
// ---------------------------------------------------------------------------

class _AllocationBody extends StatefulWidget {
  final AssetAllocation allocation;

  const _AllocationBody(this.allocation);

  @override
  State<_AllocationBody> createState() => _AllocationBodyState();
}

class _AllocationBodyState extends State<_AllocationBody> {
  AssetAllocationLine? _hovered;

  @override
  Widget build(BuildContext context) {
    final chart = _AllocationChart(allocation: widget.allocation, hovered: _hovered, onHovered: _onHovered);
    final table = _AllocationTable(allocation: widget.allocation, hovered: _hovered, onHovered: _onHovered);

    return LayoutBuilder(
      builder: (context, constraints) => ViewSettings.isCompactContent(constraints)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ViewSettings.categorySectionPadding,
              children: [Center(child: chart), table],
            )
          : Row(
              spacing: ViewSettings.categorySectionGap,
              children: [chart, Expanded(child: table)],
            ),
    );
  }

  void _onHovered(AssetAllocationLine? line) {
    if (line == _hovered) return;

    setState(() => _hovered = line);
  }
}

// ---------------------------------------------------------------------------
// Donut chart with the total in the center
// ---------------------------------------------------------------------------

class _AllocationChart extends StatelessWidget {
  static const double _topDegrees = -90;
  static const double _centerRadius =
      ViewSettings.allocationChartSize / 2 - ViewSettings.allocationRingWidth - ViewSettings.allocationHoverGrowth;

  final AssetAllocation allocation;
  final AssetAllocationLine? hovered;
  final ValueChanged<AssetAllocationLine?> onHovered;

  const _AllocationChart({required this.allocation, required this.hovered, required this.onHovered});

  @override
  Widget build(BuildContext context) {
    final lines = allocation.lines;

    return SizedBox.square(
      dimension: ViewSettings.allocationChartSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: _topDegrees,
              centerSpaceRadius: _centerRadius,
              sectionsSpace: lines.length > 1 ? ViewSettings.allocationSliceGap : 0,
              pieTouchData: PieTouchData(touchCallback: _onTouched),
              sections: [
                for (final line in lines)
                  PieChartSectionData(
                    value: line.cents.toDouble(),
                    color: AssetClassAppearance.colorOf(line.assetClass),
                    radius: line == hovered
                        ? ViewSettings.allocationRingWidth + ViewSettings.allocationHoverGrowth
                        : ViewSettings.allocationRingWidth,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: _centerRadius * 2 - ViewSettings.categorySectionPadding,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Money.formatCurrency(allocation.totalCents),
                  style: const TextStyle(
                    fontSize: ViewSettings.summaryValueFontSize,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onTouched(FlTouchEvent event, PieTouchResponse? response) {
    final index = response?.touchedSection?.touchedSectionIndex ?? -1;
    onHovered(event.isInterestedForInteractions && index >= 0 ? allocation.lines[index] : null);
  }
}

// ---------------------------------------------------------------------------
// Percent and amount of each class
// ---------------------------------------------------------------------------

class _AllocationTable extends StatelessWidget {
  final AssetAllocation allocation;
  final AssetAllocationLine? hovered;
  final ValueChanged<AssetAllocationLine?> onHovered;

  const _AllocationTable({required this.allocation, required this.hovered, required this.onHovered});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FlexTable(
      expand: false,
      emptyText: '',
      columns: [
        FlexColumn(loc.column_assetClass, flex: 2),
        FlexColumn(loc.column_share, alignEnd: true),
        FlexColumn(loc.column_amount, alignEnd: true),
      ],
      rows: [
        for (final line in allocation.lines)
          FlexTableRow([
            Row(
              spacing: ViewSettings.headerIconGap,
              children: [
                AssetClassBadge(line.assetClass),
                Expanded(child: TableText(AssetStrings.nameOf(line.assetClass))),
              ],
            ),
            TableText(
              Money.formatPercent(allocation.rateOf(line)),
              style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
            ),
            MoneyText(line.cents),
          ], highlighted: line == hovered, onHover: (hovering) => onHovered(hovering ? line : null)),
      ],
    );
  }
}
