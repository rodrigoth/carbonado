import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/theme/status_colors.dart';

// ---------------------------------------------------------------------------
// Table description
// ---------------------------------------------------------------------------

class FlexColumn {
  final String label;
  final int flex;
  final bool alignEnd;
  final double? width;

  const FlexColumn(this.label, {this.flex = 1, this.alignEnd = false, this.width});
}

class FlexTableRow {
  final List<Widget> cells;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHover;
  final bool highlighted;
  final Color? color;

  const FlexTableRow(this.cells, {this.onTap, this.onHover, this.highlighted = false, this.color});
}

// ---------------------------------------------------------------------------
// Flex table
// ---------------------------------------------------------------------------

class FlexTable extends StatefulWidget {
  final List<FlexColumn> columns;
  final List<FlexTableRow> rows;
  final String emptyText;
  final bool expand;

  const FlexTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.emptyText,
    this.expand = true,
  });

  @override
  State<FlexTable> createState() => _FlexTableState();
}

class _FlexTableState extends State<FlexTable> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final header = _buildCells([for (final column in widget.columns) _HeaderText(column.label)]);
    final rows = widget.rows;

    if (!widget.expand) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const Divider(height: 1),
          if (rows.isEmpty) EmptyState(widget.emptyText),
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) const Divider(height: 1),
            _buildRow(rows[index]),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: header,
        ),
        const Divider(height: 1),
        Expanded(
          child: rows.isEmpty
              ? Center(child: EmptyState(widget.emptyText))
              : Scrollbar(
                  controller: _scrollController,
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) => _buildRow(rows[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildRow(FlexTableRow row) => _HoverRow(
    onTap: row.onTap,
    onHover: row.onHover,
    highlighted: row.highlighted,
    color: row.color,
    child: _buildCells(row.cells),
  );

  Widget _buildCell(FlexColumn column, Widget child, {required bool isLast}) {
    final cell = Padding(
      padding: EdgeInsets.only(right: isLast ? 0 : ViewSettings.tableCellGap),
      child: Align(alignment: column.alignEnd ? Alignment.centerRight : Alignment.centerLeft, child: child),
    );
    final width = column.width;

    return width == null ? Expanded(flex: column.flex, child: cell) : SizedBox(width: width, child: cell);
  }

  Widget _buildCells(List<Widget> cells) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ViewSettings.tableRowInset,
        vertical: ViewSettings.tableRowPadding,
      ),
      child: Row(
        children: [
          for (var index = 0; index < widget.columns.length; index++)
            _buildCell(widget.columns[index], cells[index], isLast: index == widget.columns.length - 1),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Table rows
// ---------------------------------------------------------------------------

class _HeaderText extends StatelessWidget {
  final String text;

  const _HeaderText(this.text);

  @override
  Widget build(BuildContext context) {
    return TableText(
      text,
      style: TextStyle(
        fontSize: ViewSettings.tableHeaderFontSize,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _HoverRow extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHover;
  final bool highlighted;
  final Color? color;

  const _HoverRow({
    required this.child,
    required this.onTap,
    required this.onHover,
    required this.highlighted,
    required this.color,
  });

  @override
  State<_HoverRow> createState() => _HoverRowState();
}

class _HoverRowState extends State<_HoverRow> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;

    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color:
                widget.color ??
                (_hovering || widget.highlighted ? Theme.of(context).colorScheme.surfaceContainerLow : null),
            borderRadius: BorderRadius.circular(ViewSettings.tableRowRadius),
          ),
          child: widget.child,
        ),
      ),
    );
  }

  void _onHover(bool hovering) {
    setState(() => _hovering = hovering);
    widget.onHover?.call(hovering);
  }
}

// ---------------------------------------------------------------------------
// Table cells
// ---------------------------------------------------------------------------

class TableText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const TableText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: ViewSettings.tableFontSize).merge(style),
    );
  }
}

class MoneyText extends StatelessWidget {
  final int cents;
  final bool bold;
  final bool colorPositive;
  final bool colorNegative;

  const MoneyText(
    this.cents, {
    super.key,
    this.bold = false,
    this.colorPositive = false,
    this.colorNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    return TableText(
      Money.formatCurrency(cents),
      style: TextStyle(
        fontFeatures: const [FontFeature.tabularFigures()],
        fontWeight: bold ? FontWeight.w600 : null,
        color: _color(context),
      ),
    );
  }

  Color? _color(BuildContext context) {
    if (colorPositive && cents > 0) return StatusColors.positive;
    if (colorNegative && cents < 0) return Theme.of(context).colorScheme.error;

    return null;
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool highlighted;
  final bool warning;

  const StatusPill(this.label, {super.key, this.icon, this.highlighted = false, this.warning = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = warning
        ? cs.errorContainer
        : highlighted
        ? cs.primaryContainer
        : cs.surfaceContainerHigh;
    final foreground = warning
        ? cs.onErrorContainer
        : highlighted
        ? cs.primary
        : cs.onSurfaceVariant;

    final icon = this.icon;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: ViewSettings.pillFontSize,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ViewSettings.pillPaddingHorizontal,
        vertical: ViewSettings.pillPaddingVertical,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(ViewSettings.pillRadius),
      ),
      child: icon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: ViewSettings.pillIconSize, color: foreground),
                const SizedBox(width: ViewSettings.pillIconGap),
                Flexible(child: text),
              ],
            ),
    );
  }
}

class RowActions extends StatelessWidget {
  final List<RowAction> actions;

  const RowActions(this.actions, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, spacing: ViewSettings.rowActionGap, children: actions);
  }
}

class RowAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool visible;

  const RowAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.visible = true,
  });

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: visible,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: IconButton(
        icon: Icon(icon),
        iconSize: ViewSettings.rowActionSize,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.all(ViewSettings.rowActionPadding),
        constraints: const BoxConstraints(),
        style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class EmptyState extends StatelessWidget {
  final String text;

  const EmptyState(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.all(ViewSettings.emptyPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: ViewSettings.emptyIconSize, color: color),
          const SizedBox(height: ViewSettings.emptyGap),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: ViewSettings.tableFontSize, color: color),
          ),
        ],
      ),
    );
  }
}
