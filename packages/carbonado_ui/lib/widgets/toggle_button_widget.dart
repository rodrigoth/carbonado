import 'package:material_ui/material_ui.dart';

class ToggleButton extends StatelessWidget {
  final bool selected;
  final ValueChanged<bool> onChanged;
  final double width;
  final double fontSize;

  /// Optional label shown when [selected] is true.
  final String? selectedLabel;

  /// Optional label shown when [selected] is false.
  final String? unselectedLabel;

  const ToggleButton({
    super.key,
    required this.selected,
    required this.onChanged,
    this.width = 100,
    this.fontSize = 10,
    this.selectedLabel,
    this.unselectedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayLabel = selected ? (selectedLabel ?? 'Enabled') : (unselectedLabel ?? 'Disabled');

    return GestureDetector(
      onTap: () => onChanged(!selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant),
        ),
        child: Text(
          displayLabel,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
