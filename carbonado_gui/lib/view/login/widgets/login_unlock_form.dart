import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';

// ---------------------------------------------------------------------------
// Unlock with the password
// ---------------------------------------------------------------------------

class LoginUnlockForm extends StatefulWidget {
  final String userName;
  final Future<String?> Function(String password) onUnlock;
  final VoidCallback onForgotPassword;

  const LoginUnlockForm({super.key, required this.userName, required this.onUnlock, required this.onForgotPassword});

  @override
  State<LoginUnlockForm> createState() => _LoginUnlockFormState();
}

class _LoginUnlockFormState extends State<LoginUnlockForm> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoginHint(loc.login_hint(widget.userName)),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginTextField(
          label: loc.login_password,
          controller: _password,
          obscure: true,
          autofocus: true,
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_button_login,
          busyLabel: loc.login_button_loggingIn,
          icon: Icons.lock_open,
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: LoginLayout.hintGap),
        TextButton(onPressed: _busy ? null : widget.onForgotPassword, child: Text(loc.login_forgotPassword)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onUnlock(_password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error != null) _password.clear();
    });
  }
}
