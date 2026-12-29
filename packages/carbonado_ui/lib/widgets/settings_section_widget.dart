import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class SettingsSectionWidget extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSectionWidget({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: ViewSettings.titleFontSize, fontWeight: FontWeight.w600),
        ),
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .55)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [..._withDividers(children)]),
        ),
      ],
    );
  }

  static List<Widget> _withDividers(List<Widget> items) {
    final out = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      out.add(items[i]);
      if (i != items.length - 1) out.add(const Divider(height: 1));
    }
    return out;
  }
}

class SettingRow extends StatelessWidget {
  static const int labelFlex = 7;
  static const int trailFlex = 4;

  final String title;
  final String? subtitle;
  final Widget trailing;
  final Widget? titleTrailing;
  final String? warningTooltip;

  const SettingRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.titleTrailing,
    this.warningTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final titleStyle = theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600);

    final subtitleStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.textTheme.bodyMedium?.color?.withValues(alpha: .72),
      height: 1,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: labelFlex,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(title, style: titleStyle),
                    if (warningTooltip != null) ...[
                      const SizedBox(width: 4),
                      Tooltip(
                        message: warningTooltip!,
                        child: Icon(Icons.warning_amber_rounded, size: 14, color: Theme.of(context).colorScheme.error),
                      ),
                    ],
                    if (titleTrailing != null) ...[const SizedBox(width: 4), titleTrailing!],
                  ],
                ),
                if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: subtitleStyle)],
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: trailFlex,
            child: Align(alignment: Alignment.centerRight, child: trailing),
          ),
        ],
      ),
    );
  }
}
