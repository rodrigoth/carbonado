import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/icon_button_widget.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// Group of settings
// ---------------------------------------------------------------------------

class SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsGroup({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: ViewSettings.titleFontSize, fontWeight: FontWeight.w600),
        ),
        SettingsSectionWidget(children: children),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Field followed by buttons
// ---------------------------------------------------------------------------

class FieldWithButtons extends StatelessWidget {
  final Widget field;
  final List<Widget> buttons;

  const FieldWithButtons({super.key, required this.field, required this.buttons});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: ViewSettings.toolbarSpacing,
      children: [
        Expanded(child: field),
        ...buttons,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Icon button of a setting
// ---------------------------------------------------------------------------

class SettingIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const SettingIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButtonWidget(
      icon: icon,
      tooltip: tooltip,
      buttonWidth: ViewSettings.iconButtonWidth,
      onPressed: onPressed,
    );
  }
}
