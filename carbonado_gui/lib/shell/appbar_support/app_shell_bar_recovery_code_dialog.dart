part of '../app_shell_bar.dart';

// ---------------------------------------------------------------------------
// New recovery code dialog
// ---------------------------------------------------------------------------

class _RecoveryCodeDialog extends StatefulWidget {
  const _RecoveryCodeDialog();

  @override
  State<_RecoveryCodeDialog> createState() => _RecoveryCodeDialogState();
}

class _RecoveryCodeDialogState extends State<_RecoveryCodeDialog> {
  final LoginService _login = GetIt.instance<LoginService>();
  final TextEditingController _current = TextEditingController();
  late final int? _createdMs = _login.recoveryCreatedMs;
  String? _code;
  bool _confirmed = false;
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final code = _code;
    final error = _error;

    final canClose = code == null || error != null;

    return PopScope(
      canPop: canClose,
      child: AlertDialog(
        title: Text(loc.recoveryCode_title),
        content: SizedBox(
          width: ViewSettings.dialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.fieldGap,
            children: [
              if (code == null) ..._passwordStep(loc),
              if (code != null)
                RecoveryCodePanel(
                  code: code,
                  onConfirmedChanged: (confirmed) => setState(() => _confirmed = confirmed),
                ),
              if (error != null) FormError(error),
            ],
          ),
        ),
        actions: [
          if (canClose)
            TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(loc.common_cancel)),
          if (code == null)
            FilledButton(
              onPressed: _busy ? null : _make,
              child: Text(_busy ? loc.login_working : loc.recoveryCode_make),
            ),
          if (code != null)
            FilledButton(onPressed: _confirmed ? _save : null, child: Text(loc.recoveryCode_saveButton)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<Widget> _passwordStep(AppLocalizations loc) {
    final createdMs = _createdMs;
    return [
      if (createdMs != null)
        Text(loc.recoveryCode_made(DateFormat.yMMMMd().format(DateTime.fromMillisecondsSinceEpoch(createdMs)))),
      Text(loc.recoveryCode_hint),
      FormTextField(
        label: loc.changePassword_current,
        controller: _current,
        obscure: true,
        enabled: !_busy,
        maxLength: VaultService.passwordMaxLength,
      ),
    ];
  }

  Future<void> _make() async {
    final loc = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final made = await _login.newRecoveryCode(_current.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _code = made.data;
      _error = made.ok ? null : made.message ?? loc.common_actionFailed;
    });
  }

  void _save() {
    final loc = AppLocalizations.of(context)!;
    final saved = _login.saveNewRecoveryCode();
    if (saved.ok) {
      Navigator.pop(context, saved);
      return;
    }
    setState(() => _error = saved.message ?? loc.common_actionFailed);
  }
}
