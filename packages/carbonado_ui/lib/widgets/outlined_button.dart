import 'package:material_ui/material_ui.dart';

class ButtonWidget extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback? onPressed;
  final int? buttonWidth;
  final bool isSelected;
  const ButtonWidget({
    super.key,
    this.icon,
    required this.label,
    required this.onPressed,
    this.buttonWidth,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = Theme.of(context).colorScheme.primary;
    final style = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
      backgroundColor: isSelected ? selectedColor.withValues(alpha: 0.12) : null,
      side: BorderSide(color: isSelected ? selectedColor : Theme.of(context).colorScheme.outline),
    );

    return SizedBox(
      width: buttonWidth?.toDouble(),
      child: icon == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: _buildLabel())
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18, color: isSelected ? selectedColor : null),
              label: _buildLabel(),
              style: style,
            ),
    );
  }

  Widget _buildLabel() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, maxLines: 1),
    );
  }
}
