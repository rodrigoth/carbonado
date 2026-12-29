import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';

// ---------------------------------------------------------------------------
// First run: name and password
// ---------------------------------------------------------------------------

class LoginSetupForm extends StatefulWidget {
  final String initialName;
  final String hint;
  final Future<String?> Function(String name, String password, String confirmPassword) onCreate;
  final VoidCallback onJoin;
  final VoidCallback onRestore;

  const LoginSetupForm({
    super.key,
    required this.initialName,
    required this.hint,
    required this.onCreate,
    required this.onJoin,
    required this.onRestore,
  });

  @override
  State<LoginSetupForm> createState() => _LoginSetupFormState();
}

class _LoginSetupFormState extends State<LoginSetupForm> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  late final TextEditingController _name = TextEditingController(text: widget.initialName);
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _name.dispose();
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
        LoginTextField(label: loc.login_setup_name, controller: _name, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.login_password,
          controller: _password,
          obscure: true,
          autofocus: true,
          enabled: !_busy,
        ),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.login_confirmPassword,
          controller: _confirm,
          obscure: true,
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginHint(loc.login_setup_warning),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_setup_button,
          busyLabel: loc.login_working,
          icon: Icons.lock_outline,
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: LoginLayout.hintGap),
        TextButton(onPressed: _busy ? null : widget.onJoin, child: Text(loc.login_join)),
        TextButton(onPressed: _busy ? null : widget.onRestore, child: Text(loc.login_restore)),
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
    final error = await widget.onCreate(_name.text, _password.text, _confirm.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }
}
