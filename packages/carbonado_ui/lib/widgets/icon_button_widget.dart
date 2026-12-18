import 'package:material_ui/material_ui.dart';

class IconButtonWidget extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final int buttonWidth;
  final double iconSize;
  final String? tooltip;

  const IconButtonWidget({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.buttonWidth,
    this.iconSize = 18,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = this.tooltip;
    final button = SizedBox(
      width: buttonWidth.toDouble(),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        child: Center(child: Icon(icon, size: iconSize)),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
