import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/widgets/snack_widget.dart';

// ---------------------------------------------------------------------------
// Operation result feedback
// ---------------------------------------------------------------------------

void showOpResult(BuildContext context, OpResult<Object?> result, {String? successMessage}) {
  if (!result.ok) {
    final fallback = AppLocalizations.of(context)!.common_actionFailed;
    SnackWidget.show(context, result.message ?? fallback, isError: true);
    return;
  }

  final warning = result.warning;
  final text = [?successMessage, ?warning].join(' ');
  if (text.isEmpty) return;

  SnackWidget.show(context, text, isWarning: warning != null);
}
