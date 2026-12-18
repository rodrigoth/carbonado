import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Login layout
// ---------------------------------------------------------------------------

abstract final class LoginLayout {
  static const double fieldGap = 12;
  static const double sectionGap = 24;
  static const double hintGap = 12;
  static const double spinnerSize = 16;
  static const double spinnerStroke = 2;
  static const double buttonPadding = 12;
  static const double buttonFontSize = 16;
}

// ---------------------------------------------------------------------------
// Login text field
// ---------------------------------------------------------------------------

class LoginTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  const LoginTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
    this.autofocus = false,
    this.enabled = true,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        autofocus: autofocus,
        enabled: enabled,
        onSubmitted: onSubmitted,
        style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
        decoration: fieldDecoration(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Login hint and error
// ---------------------------------------------------------------------------

class LoginHint extends StatelessWidget {
  final String text;

  const LoginHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}

class LoginError extends StatelessWidget {
  final String? text;

  const LoginError(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final message = text;
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: LoginLayout.fieldGap),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Login submit button
// ---------------------------------------------------------------------------

class LoginSubmitButton extends StatelessWidget {
  final String label;
  final String busyLabel;
  final IconData icon;
  final bool busy;
  final VoidCallback? onPressed;

  const LoginSubmitButton({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.icon,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const SizedBox(
              width: LoginLayout.spinnerSize,
              height: LoginLayout.spinnerSize,
              child: CircularProgressIndicator(strokeWidth: LoginLayout.spinnerStroke),
            )
          : Icon(icon),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: LoginLayout.buttonPadding),
        child: Text(busy ? busyLabel : label, style: const TextStyle(fontSize: LoginLayout.buttonFontSize)),
      ),
    );
  }
}
