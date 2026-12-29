import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';

// ---------------------------------------------------------------------------
// Restore a backup: file and its password or recovery code
// ---------------------------------------------------------------------------

class LoginRestoreForm extends StatefulWidget {
  final Future<String?> Function(String path, String secret) onRestore;
  final VoidCallback onBack;

  const LoginRestoreForm({super.key, required this.onRestore, required this.onBack});

  @override
  State<LoginRestoreForm> createState() => _LoginRestoreFormState();
}

class _LoginRestoreFormState extends State<LoginRestoreForm> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final TextEditingController _secret = TextEditingController();
  XFile? _file;
  bool _busy = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _secret.dispose();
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
        LoginHint(loc.login_restore_hint),
        const SizedBox(height: LoginLayout.sectionGap),
        OutlinedButton.icon(
          onPressed: _busy ? null : _chooseFile,
          icon: const Icon(Icons.folder_open),
          label: Text(_file?.name ?? loc.login_restore_choose, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: LoginLayout.fieldGap),
        LoginTextField(
          label: loc.login_restore_secret,
          controller: _secret,
          obscure: true,
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginError(_error),
        LoginSubmitButton(
          label: loc.login_restore_button,
          busyLabel: loc.login_working,
          icon: Icons.restore,
          busy: _busy,
          onPressed: _file == null ? null : _submit,
        ),
        const SizedBox(height: LoginLayout.hintGap),
        TextButton(onPressed: _busy ? null : widget.onBack, child: Text(loc.login_back)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _chooseFile() async {
    final file = await openFile();
    if (file == null || !mounted) return;
    setState(() => _file = file);
  }

  Future<void> _submit() async {
    final file = _file;
    if (file == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onRestore(file.path, _secret.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }
}
