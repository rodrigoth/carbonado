import 'package:material_ui/material_ui.dart';
import 'package:carbonado_gui/shell/app_menu_item.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Sidebar
// ---------------------------------------------------------------------------

class AppSidebar extends StatelessWidget {
  static const double _width = 260;
  static const double _compactWidth = 76;
  static const double _scrollAreaTopInset = 8;
  static const double _scrollbarRightPadding = 15;

  final List<MenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const AppSidebar({super.key, required this.items, required this.selectedIndex, required this.onTap});

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final entries = _entries;
    final compact = ViewSettings.isCompact(context);

    return Container(
      width: compact ? _compactWidth : _width,
      decoration: BoxDecoration(color: cs.surfaceContainerLow),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: _scrollAreaTopInset),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 8, 8 + _scrollbarRightPadding, 8),
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final entry = entries[i];

              if (entry is _SidebarHeader) {
                return compact
                    ? _CompactCategoryGap(isFirst: i == 0)
                    : _CategoryHeader(label: entry.label, isFirst: i == 0);
              }

              final item = entry as _SidebarItem;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: SidebarTile(
                  icon: item.item.icon,
                  label: item.item.label,
                  selected: item.index == selectedIndex,
                  compact: compact,
                  hasDot: item.item.hasDot,
                  onTap: () => onTap(item.index),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section grouping
  // ---------------------------------------------------------------------------

  List<_SidebarEntry> get _entries {
    final entries = <_SidebarEntry>[];
    String? currentCategory;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];

      if (item.category != null && item.category != currentCategory) {
        entries.add(_SidebarHeader(label: item.category!));
      }

      currentCategory = item.category;
      entries.add(_SidebarItem(item: item, index: i));
    }

    return entries;
  }
}

// ---------------------------------------------------------------------------
// Sidebar entries
// ---------------------------------------------------------------------------

abstract class _SidebarEntry {
  const _SidebarEntry();
}

class _SidebarHeader extends _SidebarEntry {
  final String label;

  const _SidebarHeader({required this.label});
}

class _SidebarItem extends _SidebarEntry {
  final MenuItem item;
  final int index;

  const _SidebarItem({required this.item, required this.index});
}

class _CategoryHeader extends StatelessWidget {
  final String label;
  final bool isFirst;

  const _CategoryHeader({required this.label, required this.isFirst});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, isFirst ? 4 : 14, 12, 6),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .4, color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _CompactCategoryGap extends StatelessWidget {
  static const double _gap = 14;

  final bool isFirst;

  const _CompactCategoryGap({required this.isFirst});

  @override
  Widget build(BuildContext context) {
    if (isFirst) return const SizedBox.shrink();

    return const Divider(height: _gap);
  }
}

// ---------------------------------------------------------------------------
// Sidebar tile
// ---------------------------------------------------------------------------

class SidebarTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final bool hasDot;
  final VoidCallback onTap;

  const SidebarTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
    this.hasDot = false,
  });

  @override
  State<SidebarTile> createState() => _SidebarTileState();
}

class _SidebarTileState extends State<SidebarTile> {
  static final BorderRadius _radius = BorderRadius.circular(12);

  bool _hovering = false;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final bool selected = widget.selected;

    final bg = selected
        ? cs.primaryContainer.withValues(alpha: .95)
        : (_hovering ? cs.surfaceContainerHigh.withValues(alpha: .10) : Colors.transparent);

    final borderColor = selected ? cs.primary.withValues(alpha: .35) : cs.outlineVariant.withValues(alpha: .35);

    final iconColor = selected ? cs.primary : cs.onSurfaceVariant;
    final textColor = selected ? cs.onSurface : cs.onSurfaceVariant;

    final icon = Badge(
      isLabelVisible: widget.hasDot,
      backgroundColor: cs.primary,
      child: Icon(widget.icon, size: 20, color: iconColor),
    );

    return MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: _radius,
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: _radius,
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: widget.compact
                  ? Tooltip(message: widget.label, child: icon)
                  : Row(
                      children: [
                        icon,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setHover(bool value) {
    if (_hovering == value) return;
    setState(() => _hovering = value);
  }
}
