import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';

// ---------------------------------------------------------------------------
// Forgot password: recovery code and new password
// ---------------------------------------------------------------------------

class LoginRecoverForm extends StatefulWidget {
  final String hint;
  final Future<String?> Function(String recoveryCode, String newPassword, String confirmPassword) onRecover;
  final VoidCallback? onBack;
  final VoidCallback? onJoin;

  const LoginRecoverForm({super.key, required this.hint, required this.onRecover, this.onBack, this.onJoin});

  @override
  State<LoginRecoverForm> createState() => _LoginRecoverFormState();
}

class _LoginRecoverFormState extends State<LoginRecoverForm> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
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
        LoginHint(widget.hint),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginTextField(label: loc.login_recover_code, controller: _code, autofocus: true, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(label: loc.login_newPassword, controller: _password, obscure: true, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.login_confirmPassword,
          controller: _confirm,
          obscure: true,
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_recover_button,
          busyLabel: loc.login_working,
          icon: Icons.key,
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: LoginLayout.hintGap),
        if (widget.onJoin case final onJoin?) TextButton(onPressed: _busy ? null : onJoin, child: Text(loc.login_join)),
        if (widget.onBack case final onBack?) TextButton(onPressed: _busy ? null : onBack, child: Text(loc.login_back)),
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
    final error = await widget.onRecover(_code.text, _password.text, _confirm.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }
}
