import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/category_appearance.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Category cell
// ---------------------------------------------------------------------------

class CategoryCell extends StatelessWidget {
  final Category? category;
  final String name;

  const CategoryCell({super.key, required this.category, required this.name});

  @override
  Widget build(BuildContext context) {
    final category = this.category;

    return Row(
      children: [
        if (category != null) CategoryBadge(category),
        const SizedBox(width: ViewSettings.summaryIconGap),
        Expanded(child: TableText(name)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Usage bar
// ---------------------------------------------------------------------------

class UsageBar extends StatelessWidget {
  static const int _percentFactor = 100;

  final int realCents;
  final int plannedCents;
  final Category? category;
  final bool warnWhenOver;

  const UsageBar({
    super.key,
    required this.realCents,
    required this.plannedCents,
    required this.category,
    required this.warnWhenOver,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final isOver = warnWhenOver && realCents > plannedCents;
    final category = this.category;
    final barColor = category == null ? cs.primary : CategoryAppearance.colorOf(category.colorValue);

    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: plannedCents > 0 ? (realCents / plannedCents).clamp(0.0, 1.0) : 0,
            minHeight: ViewSettings.progressHeight,
            borderRadius: BorderRadius.circular(ViewSettings.progressRadius),
            backgroundColor: cs.surfaceContainerHigh,
            color: isOver ? cs.error : barColor,
          ),
        ),
        const SizedBox(width: ViewSettings.progressLabelGap),
        SizedBox(
          width: ViewSettings.progressLabelWidth,
          child: Text(
            plannedCents > 0 ? loc.budget_percent((realCents * _percentFactor / plannedCents).round()) : '',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: ViewSettings.tableHeaderFontSize,
              fontWeight: isOver ? FontWeight.w600 : null,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isOver ? cs.error : cs.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Summary tile
// ---------------------------------------------------------------------------

class SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int cents;
  final String? caption;
  final Color? color;

  const SummaryTile({super.key, required this.icon, required this.label, required this.cents, this.caption, this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle = TextStyle(fontSize: ViewSettings.summaryLabelFontSize, color: cs.onSurfaceVariant);
    final caption = this.caption;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(ViewSettings.summaryTilePadding),
        decoration: BoxDecoration(
          color: color ?? cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(ViewSettings.summaryTileRadius),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: ViewSettings.summaryIconSize, color: cs.onSurfaceVariant),
                const SizedBox(width: ViewSettings.summaryIconGap),
                Expanded(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
                ),
              ],
            ),
            const SizedBox(height: ViewSettings.summaryValueGap),
            Text(
              Money.formatCurrency(cents),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ViewSettings.summaryValueFontSize,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: cents < 0 ? cs.error : cs.onSurface,
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: ViewSettings.summaryValueGap),
              Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
            ],
          ],
        ),
      ),
    );
  }
}
