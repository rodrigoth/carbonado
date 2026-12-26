import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Chart legend item
// ---------------------------------------------------------------------------

class LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const LegendItem({super.key, required this.color, required this.label});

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
