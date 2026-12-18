import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';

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

  final TextEditingController _address = TextEditingController();
  final TextEditingController _user = TextEditingController();
  final TextEditingController _appPassword = TextEditingController();
  final TextEditingController _password = TextEditingController();
  WebDavPreset? _preset;
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _address.dispose();
    _user.dispose();
    _appPassword.dispose();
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
        FormDropdownField<WebDavPreset>(
          label: loc.sync_preset,
          value: _preset,
          items: WebDavPreset.values,
          labelOf: (preset) => webDavPresetLabel(loc, preset),
          onChanged: _choosePreset,
        ),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(label: loc.sync_address, controller: _address, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(label: loc.sync_user, controller: _user, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(label: loc.sync_appPassword, controller: _appPassword, obscure: true, enabled: !_busy),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.login_password,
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

  void _choosePreset(WebDavPreset preset) => setState(() {
    _preset = preset;
    _address.text = preset.address;
  });

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onJoin(
      LoginJoinRequest(
        address: _address.text,
        user: _user.text,
        appPassword: _appPassword.text,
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
