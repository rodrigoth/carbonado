import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Icon picker
// ---------------------------------------------------------------------------

class IconPicker extends StatelessWidget {
  final List<IconData> icons;
  final IconData selected;
  final Color color;
  final ValueChanged<IconData> onChanged;

  const IconPicker({
    super.key,
    required this.icons,
    required this.selected,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Wrap(
      spacing: ViewSettings.pickerSpacing,
      runSpacing: ViewSettings.pickerSpacing,
      children: [
        for (final icon in icons)
          _PickerItem(
            isSelected: icon == selected,
            selectedColor: color,
            shape: BoxShape.rectangle,
            onTap: () => onChanged(icon),
            child: Icon(icon, size: ViewSettings.pickerIconSize, color: icon == selected ? color : cs.onSurfaceVariant),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Color picker
// ---------------------------------------------------------------------------

class ColorPicker extends StatelessWidget {
  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onChanged;

  const ColorPicker({super.key, required this.colors, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: ViewSettings.pickerSpacing,
      runSpacing: ViewSettings.pickerSpacing,
      children: [
        for (final color in colors)
          _PickerItem(
            isSelected: color.toARGB32() == selected.toARGB32(),
            selectedColor: color,
            shape: BoxShape.circle,
            onTap: () => onChanged(color),
            child: Container(
              margin: const EdgeInsets.all(ViewSettings.pickerBorderWidth),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Picker item
// ---------------------------------------------------------------------------

class _PickerItem extends StatelessWidget {
  final bool isSelected;
  final Color selectedColor;
  final BoxShape shape;
  final VoidCallback onTap;
  final Widget child;

  const _PickerItem({
    required this.isSelected,
    required this.selectedColor,
    required this.shape,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isCircle = shape == BoxShape.circle;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: ViewSettings.pickerItemSize,
          height: ViewSettings.pickerItemSize,
          decoration: BoxDecoration(
            shape: shape,
            color: isSelected && !isCircle ? selectedColor.withValues(alpha: ViewSettings.categoryBadgeAlpha) : null,
            borderRadius: isCircle ? null : BorderRadius.circular(ViewSettings.fieldRadius),
            border: Border.all(
              color: isSelected ? selectedColor : cs.outlineVariant,
              width: isSelected ? ViewSettings.pickerBorderWidth : ViewSettings.pickerIdleBorderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
