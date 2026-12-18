part of '../app_shell_bar.dart';

// ---------------------------------------------------------------------------
// Change password dialog
// ---------------------------------------------------------------------------

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final LoginService _login = GetIt.instance<LoginService>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _current.dispose();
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
    final error = _error;

    return AlertDialog(
      title: Text(loc.changePassword_title),
      content: SizedBox(
        width: ViewSettings.dialogWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ViewSettings.fieldGap,
          children: [
            FormTextField(
              label: loc.changePassword_current,
              controller: _current,
              obscure: true,
              enabled: !_busy,
              maxLength: VaultService.passwordMaxLength,
            ),
            FormTextField(
              label: loc.login_newPassword,
              controller: _password,
              obscure: true,
              enabled: !_busy,
              maxLength: VaultService.passwordMaxLength,
            ),
            FormTextField(
              label: loc.login_confirmPassword,
              controller: _confirm,
              obscure: true,
              enabled: !_busy,
              maxLength: VaultService.passwordMaxLength,
            ),
            if (error != null) FormError(error),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(loc.common_cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? loc.login_working : loc.changePassword_title),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _submit() async {
    final loc = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await _login.changePassword(
      currentPassword: _current.text,
      newPassword: _password.text,
      confirmPassword: _confirm.text,
    );
    if (!mounted) return;
    if (result.ok) {
      Navigator.pop(context, result);
      return;
    }
    setState(() {
      _busy = false;
      _error = result.message ?? loc.common_actionFailed;
    });
  }
}
