import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Form dialog helpers
// ---------------------------------------------------------------------------

OpResult<Object?> invalidForm(String message) => OpResult.fail(code: OpErrorCode.invalidValue, message: message);

Future<void> showFormDialog(
  BuildContext context, {
  required Widget dialog,
  required String successMessage,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<OpResult<Object?>>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => dialog,
  );
  if (result == null || !context.mounted) return;

  showOpResult(context, result, successMessage: successMessage);
}

// ---------------------------------------------------------------------------
// Form dialog
// ---------------------------------------------------------------------------

class FormDialog extends StatefulWidget {
  final String title;
  final String submitLabel;
  final OpResult<Object?> Function() onSubmit;
  final List<Widget> children;
  final double width;

  const FormDialog({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.children,
    this.width = ViewSettings.dialogWidth,
  });

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  String? _errorText;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final errorText = _errorText;

    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(
        ViewSettings.dialogPadding,
        ViewSettings.dialogPaddingTop,
        ViewSettings.dialogPadding - ViewSettings.scrollbarGutter,
        ViewSettings.dialogPadding,
      ),
      content: SizedBox(
        width: widget.width + ViewSettings.scrollbarGutter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final child in widget.children) ...[child, const SizedBox(height: ViewSettings.fieldGap)],
                  ],
                ),
              ),
            ),
            if (errorText != null) ...[const SizedBox(height: ViewSettings.fieldGap), FormError(errorText)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_cancel)),
        FilledButton(onPressed: _onSubmitPressed, child: Text(widget.submitLabel)),
      ],
    );
  }

  void _onSubmitPressed() {
    final loc = AppLocalizations.of(context)!;
    final result = widget.onSubmit();
    if (result.ok) {
      Navigator.pop(context, result);
      return;
    }

    setState(() => _errorText = result.message ?? loc.common_actionFailed);
  }
}

// ---------------------------------------------------------------------------
// Form error
// ---------------------------------------------------------------------------

class FormError extends StatelessWidget {
  final String message;
  final bool isWarning;

  const FormError(this.message, {super.key, this.isWarning = false});

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? StatusColors.warning : Theme.of(context).colorScheme.error;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(isWarning ? Icons.warning_amber : Icons.error_outline, size: ViewSettings.errorIconSize, color: color),
        const SizedBox(width: ViewSettings.errorIconGap),
        Expanded(
          child: Text(message, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}
