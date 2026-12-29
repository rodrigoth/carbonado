import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Status bar chip: colored dot and label
// ---------------------------------------------------------------------------

class StatusChip extends StatelessWidget {
  static const double _dotSize = 8;
  static const double _dotGap = 6;
  static const double _fontSize = 12;
  static const double _radius = 12;
  static const EdgeInsets _padding = EdgeInsets.symmetric(horizontal: 8, vertical: 2);

  final Color color;
  final String label;
  final String? tooltip;
  final VoidCallback? onTap;

  const StatusChip({super.key, required this.color, required this.label, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final chip = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_radius),
      child: Padding(
        padding: _padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: _dotGap),
            Text(
              label,
              style: TextStyle(fontSize: _fontSize, color: Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
    final message = tooltip;
    return message == null ? chip : Tooltip(message: message, child: chip);
  }
}
