import 'dart:async';

import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/sync_progress.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Sync progress dialog
// ---------------------------------------------------------------------------

Future<OpResult<T>> runWithSyncProgress<T>(
  BuildContext context, {
  required String title,
  required Future<OpResult<T>> Function() action,
}) async {
  final navigator = Navigator.of(context);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SyncProgressDialog(title: title),
    ),
  );
  try {
    return await action();
  } finally {
    navigator.pop();
  }
}

Future<void> syncNow(BuildContext context, Future<OpResult<SyncReport>> Function() run) async {
  final loc = AppLocalizations.of(context)!;
  final result = await runWithSyncProgress(context, title: loc.sync_now, action: run);
  if (!context.mounted) return;

  final report = result.data;
  showOpResult(
    context,
    result,
    successMessage: report == null ? null : loc.sync_finished(report.receivedChanges, report.sentChanges),
  );
}

class SyncProgressDialog extends StatelessWidget {
  final String title;

  const SyncProgressDialog({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final controller = GetIt.instance<SyncStatusController>();
    final loc = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: ViewSettings.dialogWidth,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final progress = controller.progress;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ViewSettings.titleGap,
                children: [
                  Text(_label(progress, loc)),
                  LinearProgressIndicator(value: _fraction(progress)),
                ],
              );
            },
          ),
        ),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => TextButton(
              onPressed: controller.cancelling ? null : controller.cancel,
              child: Text(controller.cancelling ? loc.sync_cancelling : loc.common_cancel),
            ),
          ),
        ],
      ),
    );
  }

  String _label(SyncProgress? progress, AppLocalizations loc) {
    if (progress == null) return loc.sync_running;
    final step = _stepLabel(progress.step, loc);
    if (progress.total == 0) return step;
    return loc.sync_progressCount(step, progress.done, progress.total);
  }

  double? _fraction(SyncProgress? progress) {
    if (progress == null || progress.total == 0) return null;
    return progress.done / progress.total;
  }

  String _stepLabel(SyncStep step, AppLocalizations loc) => switch (step) {
    SyncStep.keys => loc.sync_stepKeys,
    SyncStep.heads => loc.sync_stepHeads,
    SyncStep.download => loc.sync_stepDownload,
    SyncStep.upload => loc.sync_stepUpload,
    SyncStep.repair => loc.sync_stepRepair,
    SyncStep.check => loc.sync_stepCheck,
  };
}
