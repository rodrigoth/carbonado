import 'package:material_ui/material_ui.dart';

class DropdownWidget<T> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final String Function(T item) labelOf;
  final String? Function(T item)? groupOf;
  final ValueChanged<T>? onChanged;
  final IconData? icon;
  final String hintText;
  final double? borderRadius;

  DropdownWidget({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.groupOf,
    this.icon,
    this.hintText = 'Select', //
    this.borderRadius,
  });

  static const _textStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.w500);
  static const double _groupHeaderHeight = 30;
  static const double _groupHeaderFontSize = 12;
  static const double _groupHeaderPadding = 16;
  static const double _groupHeaderLetterSpacing = 0.6;

  final GlobalKey _anchorKey = GlobalKey();

  Future<void> _openMenu(BuildContext context) async {
    if (items.isEmpty || onChanged == null) return;

    final anchorContext = _anchorKey.currentContext;
    if (anchorContext == null) return;

    final button = anchorContext.findRenderObject() as RenderBox;
    final overlay = Overlay.of(anchorContext).context.findRenderObject() as RenderBox;

    final double actualWidth = button.size.width;

    final topLeft = button.localToGlobal(Offset.zero, ancestor: overlay);
    final bottomRight = button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay);

    final selected = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(topLeft.dx, bottomRight.dy + 4, overlay.size.width - topLeft.dx - actualWidth, 0),
      constraints: BoxConstraints.tightFor(width: actualWidth),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      items: _menuEntries(context),
    );

    if (selected != null) {
      onChanged!(items[selected]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = items.isNotEmpty && onChanged != null;
    final label = value == null ? hintText : labelOf(value as T);
    final radius = borderRadius;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: _anchorKey,
        onPressed: enabled ? () => _openMenu(context) : null,
        icon: icon == null ? null : Icon(icon, size: 18),
        label: Row(
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: _textStyle.copyWith(color: value == null ? cs.onSurfaceVariant : cs.onSurface),
              ),
            ),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: _textStyle,
          side: BorderSide(color: cs.outline),
          shape: radius == null ? null : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        ),
      ),
    );
  }

  List<PopupMenuEntry<int>> _menuEntries(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final entries = <PopupMenuEntry<int>>[];
    String? previousGroup;

    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final group = groupOf?.call(item);
      if (group != null && group != previousGroup) {
        entries.add(
          PopupMenuItem<int>(
            enabled: false,
            height: _groupHeaderHeight,
            padding: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: _groupHeaderPadding),
              alignment: Alignment.centerLeft,
              color: cs.primaryContainer,
              child: Text(
                group.toUpperCase(),
                style: TextStyle(
                  fontSize: _groupHeaderFontSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: _groupHeaderLetterSpacing,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
          ),
        );
      }
      previousGroup = group;

      final isSelected = item == value;
      entries.add(
        PopupMenuItem<int>(
          height: 32,
          value: index,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  labelOf(item),
                  overflow: TextOverflow.ellipsis,
                  style: _textStyle.copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500),
                ),
              ),
              if (isSelected) Icon(Icons.check, size: 16, color: cs.primary),
            ],
          ),
        ),
      );
    }

    return entries;
  }
}
