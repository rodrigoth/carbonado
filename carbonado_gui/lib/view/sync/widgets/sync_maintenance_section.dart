import 'package:material_ui/material_ui.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_account_section.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_progress_dialog.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// Repairs of the server files and the local database
// ---------------------------------------------------------------------------

class SyncMaintenanceSection extends StatelessWidget {
  final SyncController controller;

  const SyncMaintenanceSection(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return SettingsSectionWidget(
      title: loc.sync_maintenance,
      children: [
        if (controller.account != null) ...[
          _actionRow(
            title: loc.sync_repair,
            subtitle: loc.sync_repairHint,
            icon: Icons.cloud_upload_outlined,
            label: loc.sync_repairButton,
            onPressed: () => _onRepairPressed(context),
          ),
          _actionRow(
            title: loc.sync_check,
            subtitle: loc.sync_checkHint,
            icon: Icons.fact_check_outlined,
            label: loc.sync_checkButton,
            onPressed: () => _onCheckPressed(context),
          ),
        ],
        _actionRow(
          title: loc.sync_rebuild,
          subtitle: loc.sync_localHint,
          icon: Icons.restore_outlined,
          label: loc.sync_rebuildButton,
          onPressed: () => _onRebuildPressed(context),
        ),
      ],
    );
  }

  Widget _actionRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => SettingRow(
    title: title,
    subtitle: subtitle,
    trailing: ButtonWidget(
      icon: icon,
      label: label,
      buttonWidth: SyncAccountSection.buttonWidth,
      onPressed: controller.busy ? null : onPressed,
    ),
  );

  Future<void> _onRepairPressed(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final result = await runWithSyncProgress(context, title: loc.sync_repair, action: controller.repairStorage);
    if (!context.mounted) return;

    final report = result.data;
    showOpResult(
      context,
      result,
      successMessage: report == null ? null : loc.sync_repairFinished(report.checkedBlocks, report.uploadedBlocks),
    );
  }

  Future<void> _onCheckPressed(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final result = await runWithSyncProgress(context, title: loc.sync_check, action: controller.fullCheck);
    if (!context.mounted) return;

    final report = result.data;
    showOpResult(
      context,
      result,
      successMessage: report == null
          ? null
          : loc.sync_checkFinished(report.checkedBlocks, report.uploadedBlocks, report.notRepairedBlocks),
    );
  }

  Future<void> _onRebuildPressed(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final preview = controller.rebuildPreview();
    final differences = preview.data;
    if (differences == null || differences.isEmpty) {
      showOpResult(context, preview, successMessage: loc.sync_rebuildNone);
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: loc.sync_rebuildTitle,
      message: loc.sync_rebuildMessage(differences.length),
      confirmLabel: loc.sync_rebuildConfirm,
    );
    if (!confirmed || !context.mounted) return;

    final result = await controller.rebuild();
    if (!context.mounted) return;
    showOpResult(context, result, successMessage: loc.sync_rebuildDone);
  }
}
