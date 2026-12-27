import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/icon_button_widget.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

// ---------------------------------------------------------------------------
// Page header bar
// ---------------------------------------------------------------------------

class PageHeaderBar extends StatefulWidget {
  final IconData icon;
  final String title;
  final List<Widget> Function(bool compact) actions;

  const PageHeaderBar({super.key, required this.icon, required this.title, required this.actions});

  @override
  State<PageHeaderBar> createState() => _PageHeaderBarState();
}

class _PageHeaderBarState extends State<PageHeaderBar> {
  final GlobalKey _fullActionsKey = GlobalKey();
  bool _compact = false;
  double _fullActionsWidth = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppPanelBar(
      child: Row(
        children: [
          Container(
            width: ViewSettings.headerIconBox,
            height: ViewSettings.headerIconBox,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(ViewSettings.headerIconRadius),
            ),
            child: Icon(widget.icon, size: ViewSettings.headerIconSize, color: cs.primary),
          ),
          const SizedBox(width: ViewSettings.headerIconGap),
          Text(
            widget.title,
            style: const TextStyle(fontSize: ViewSettings.titleFontSize, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: ViewSettings.toolbarSpacing),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _fitActions(constraints.maxWidth));
                return _compact ? _buildCompactActions() : _buildFullActions();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullActions() {
    return UnconstrainedBox(
      alignment: Alignment.centerRight,
      constrainedAxis: Axis.vertical,
      clipBehavior: Clip.hardEdge,
      child: Row(key: _fullActionsKey, spacing: ViewSettings.toolbarSpacing, children: widget.actions(false)),
    );
  }

  Widget _buildCompactActions() {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: ViewSettings.toolbarSpacing,
      runSpacing: ViewSettings.toolbarSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: widget.actions(true),
    );
  }

  void _fitActions(double availableWidth) {
    if (!mounted) return;

    if (_compact) {
      if (availableWidth >= _fullActionsWidth) setState(() => _compact = false);
      return;
    }

    final fullWidth = (_fullActionsKey.currentContext?.findRenderObject() as RenderBox?)?.size.width;
    if (fullWidth == null || fullWidth <= availableWidth) return;

    setState(() {
      _fullActionsWidth = fullWidth;
      _compact = true;
    });
  }
}

// ---------------------------------------------------------------------------
// Header button
// ---------------------------------------------------------------------------

class HeaderButton extends StatelessWidget {
  final bool compact;
  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback? onPressed;
  final int? width;

  const HeaderButton({
    super.key,
    required this.compact,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = this.tooltip;

    if (compact) {
      return IconButtonWidget(
        icon: icon,
        tooltip: tooltip ?? label,
        buttonWidth: ViewSettings.iconButtonWidth,
        onPressed: onPressed,
      );
    }

    final button = ButtonWidget(icon: icon, label: label, buttonWidth: width, onPressed: onPressed);

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

// ---------------------------------------------------------------------------
// Section title
// ---------------------------------------------------------------------------

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ViewSettings.titleGap),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}

// ---------------------------------------------------------------------------
// Section panel
// ---------------------------------------------------------------------------

class SectionPanel extends StatelessWidget {
  final String title;
  final Widget child;

  const SectionPanel({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        Container(
          padding: const EdgeInsets.all(ViewSettings.panelPadding),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
          ),
          child: child,
        ),
      ],
    );
  }
}
