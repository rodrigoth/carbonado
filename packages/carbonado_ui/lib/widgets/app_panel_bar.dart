import 'package:material_ui/material_ui.dart';

class AppPanelBar extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double? height;
  final double radius;

  const AppPanelBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .8)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
