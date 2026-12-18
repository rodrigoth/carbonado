import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Tile section
// ---------------------------------------------------------------------------

class TileSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String trailing;
  final double tileWidth;
  final List<Widget> tiles;

  const TileSection({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
    required this.tileWidth,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: icon,
      title: title,
      trailing: trailing,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = _fittedTileWidth(constraints.maxWidth);

          return Wrap(
            spacing: ViewSettings.categoryTileGap,
            runSpacing: ViewSettings.categoryTileGap,
            children: [for (final tile in tiles) SizedBox(width: width, child: tile)],
          );
        },
      ),
    );
  }

  double _fittedTileWidth(double availableWidth) {
    const gap = ViewSettings.categoryTileGap;
    final columns = max(1, ((availableWidth + gap) / (tileWidth + gap)).floor());

    return (availableWidth - gap * (columns - 1)) / columns;
  }
}

// ---------------------------------------------------------------------------
// Section card
// ---------------------------------------------------------------------------

class SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String trailing;
  final Widget child;
  final Color? color;
  final bool expandChild;

  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
    required this.child,
    this.color,
    this.expandChild = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(ViewSettings.categorySectionPadding),
      decoration: BoxDecoration(
        color: color ?? cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: ViewSettings.headerIconBox,
                height: ViewSettings.headerIconBox,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(ViewSettings.headerIconRadius),
                ),
                child: Icon(icon, size: ViewSettings.headerIconSize, color: cs.primary),
              ),
              const SizedBox(width: ViewSettings.headerIconGap),
              Text(
                title,
                style: const TextStyle(fontSize: ViewSettings.titleFontSize, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                trailing,
                style: TextStyle(
                  fontSize: ViewSettings.labelFontSize,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: ViewSettings.categorySectionPadding),
          if (expandChild) Expanded(child: child) else child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tile frame
// ---------------------------------------------------------------------------

class TileFrame extends StatelessWidget {
  final double width;
  final double height;
  final Color borderColor;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;
  final Widget child;

  const TileFrame({
    super.key,
    required this.width,
    required this.height,
    required this.borderColor,
    required this.onHover,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: width,
          height: MediaQuery.textScalerOf(context).scale(height),
          padding: const EdgeInsets.all(ViewSettings.categoryTilePadding),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
            border: Border.all(color: borderColor),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Add tile
// ---------------------------------------------------------------------------

class AddTile extends StatefulWidget {
  final double width;
  final double height;
  final String label;
  final VoidCallback onTap;

  const AddTile({super.key, required this.width, required this.height, required this.label, required this.onTap});

  @override
  State<AddTile> createState() => _AddTileState();
}

class _AddTileState extends State<AddTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = _hovering ? cs.primary : cs.onSurfaceVariant;

    return TileFrame(
      width: widget.width,
      height: widget.height,
      borderColor: _hovering ? cs.primary : cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha),
      onHover: (hovering) => setState(() => _hovering = hovering),
      onTap: widget.onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add, size: ViewSettings.categoryTileIconSize, color: color),
          const SizedBox(height: ViewSettings.categoryTileTextGap),
          TableText(widget.label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
