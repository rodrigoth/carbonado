import 'dart:io';

import 'package:carbonado_domain/vault/recovery_code.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/login/widgets/login_form_parts.dart';
import 'package:carbonado_ui/widgets/snack_widget.dart';

// ---------------------------------------------------------------------------
// Recovery code: shown once, copied or saved, then confirmed
// ---------------------------------------------------------------------------

class RecoveryCodePanel extends StatefulWidget {
  static const String fileName = 'carbonado-recovery-code.txt';
  static const String _codeFontFamily = 'monospace';
  static const double _codeFontSize = 18;
  static const double _codePadding = 12;
  static const double _codeRadius = 8;

  final String code;
  final ValueChanged<bool> onConfirmedChanged;

  const RecoveryCodePanel({super.key, required this.code, required this.onConfirmedChanged});

  @override
  State<RecoveryCodePanel> createState() => _RecoveryCodePanelState();
}

class _RecoveryCodePanelState extends State<RecoveryCodePanel> {
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final TextEditingController _confirm = TextEditingController();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _confirm.addListener(() => widget.onConfirmedChanged(RecoveryCode.confirms(widget.code, _confirm.text)));
  }

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoginHint(loc.login_code_hint),
        const SizedBox(height: LoginLayout.sectionGap),
        Container(
          padding: const EdgeInsets.all(RecoveryCodePanel._codePadding),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(RecoveryCodePanel._codeRadius),
            border: Border.all(color: theme.colorScheme.primary),
          ),
          child: SelectableText(
            widget.code,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: RecoveryCodePanel._codeFontFamily,
              fontSize: RecoveryCodePanel._codeFontSize,
            ),
          ),
        ),
        const SizedBox(height: LoginLayout.fieldGap),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _copy,
                icon: const Icon(Icons.copy),
                label: Text(loc.login_code_copy),
              ),
            ),
            const SizedBox(width: LoginLayout.fieldGap),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saveToFile,
                icon: const Icon(Icons.save_alt),
                label: Text(loc.login_code_save),
              ),
            ),
          ],
        ),
        const SizedBox(height: LoginLayout.sectionGap),
        LoginTextField(label: loc.login_code_confirm(RecoveryCode.confirmLength), controller: _confirm),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _copy() async {
    final loc = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    SnackWidget.show(context, loc.login_code_copied);
  }

  Future<void> _saveToFile() async {
    final loc = AppLocalizations.of(context)!;
    final location = await getSaveLocation(suggestedName: RecoveryCodePanel.fileName);
    if (location == null) return;
    final saved = await _write(location.path, '${loc.login_code_fileContent(widget.code)}\n');
    if (!mounted) return;
    SnackWidget.show(context, saved ? loc.login_code_saved : loc.login_code_saveFailed, isError: !saved);
  }

  Future<bool> _write(String path, String content) async {
    try {
      await File(path).writeAsString(content);
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
