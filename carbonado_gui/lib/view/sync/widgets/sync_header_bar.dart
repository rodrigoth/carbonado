import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_progress_dialog.dart';

class SyncHeaderBar extends StatelessWidget {
  const SyncHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.sync,
      title: loc.nav_sync,
      actions: (compact) => [
        HeaderButton(
          compact: compact,
          icon: Icons.sync,
          label: controller.busy ? loc.sync_running : loc.sync_now,
          onPressed: controller.canRun ? () => _onSyncPressed(context, controller) : null,
        ),
      ],
    );
  }

  Future<void> _onSyncPressed(BuildContext context, SyncController controller) async {
    final loc = AppLocalizations.of(context)!;
    final result = await runWithSyncProgress(context, title: loc.sync_now, action: controller.run);
    if (!context.mounted) return;

    final report = result.data;
    showOpResult(
      context,
      result,
      successMessage: report == null ? null : loc.sync_finished(report.receivedChanges, report.sentChanges),
    );
  }
}
