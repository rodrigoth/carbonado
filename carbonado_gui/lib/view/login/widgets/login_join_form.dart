import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_account_fields.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';
import 'package:carbonado_gui/view/sync/webdav_account_form.dart';

// ---------------------------------------------------------------------------
// Join the data on a WebDAV server
// ---------------------------------------------------------------------------

class LoginJoinRequest {
  final String address;
  final String user;
  final String appPassword;
  final String password;

  const LoginJoinRequest({
    required this.address,
    required this.user,
    required this.appPassword,
    required this.password,
  });
}

class LoginJoinForm extends StatefulWidget {
  final Future<String?> Function(LoginJoinRequest request) onJoin;
  final VoidCallback onBack;

  const LoginJoinForm({super.key, required this.onJoin, required this.onBack});

  @override
  State<LoginJoinForm> createState() => _LoginJoinFormState();
}

class _LoginJoinFormState extends State<LoginJoinForm> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final WebDavAccountForm _form = WebDavAccountForm();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _form.dispose();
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
        LoginHint(loc.login_join_hint),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginAccountFields(form: _form, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.sync_otherKeyPassword,
          controller: _password,
          obscure: true,
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_join_button,
          busyLabel: loc.login_working,
          icon: Icons.cloud_download_outlined,
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: LoginLayout.hintGap),
        TextButton(onPressed: _busy ? null : widget.onBack, child: Text(loc.login_back)),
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
    final error = await widget.onJoin(
      LoginJoinRequest(
        address: _form.url,
        user: _form.userController.text,
        appPassword: _form.passwordController.text,
        password: _password.text,
      ),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }
}
