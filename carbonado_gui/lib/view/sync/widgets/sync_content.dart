import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/certificate_dialog.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_progress_dialog.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

class SyncContent extends StatelessWidget {
  const SyncContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();
    final loc = AppLocalizations.of(context)!;
    final cardColor = Theme.of(context).colorScheme.surfaceContainerLowest;
    final account = controller.account;

    return AppPanelBar(
      child: Scrollbar(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.categorySectionGap,
            children: [
              Row(
                spacing: ViewSettings.toolbarSpacing,
                children: [
                  _StatTile(
                    icon: Icons.cloud_upload_outlined,
                    label: loc.sync_pending,
                    value: controller.pendingChanges.toString(),
                  ),
                  _StatTile(
                    icon: Icons.cloud_download_outlined,
                    label: loc.sync_devicesWithChanges,
                    value: controller.devicesWithChanges.toString(),
                  ),
                  _StatTile(icon: Icons.computer_outlined, label: loc.sync_device, value: controller.deviceId),
                ],
              ),
              SectionCard(
                icon: Icons.cloud_outlined,
                color: cardColor,
                title: loc.sync_account,
                trailing: '',
                child: controller.showForm || account == null
                    ? _AccountForm(controller)
                    : _AccountSummary(controller, account),
              ),
              if (account != null)
                SectionCard(
                  icon: Icons.build_outlined,
                  color: cardColor,
                  title: loc.sync_server,
                  trailing: '',
                  child: _ServerFiles(controller),
                ),
              SectionCard(
                icon: Icons.restore_outlined,
                color: cardColor,
                title: loc.sync_local,
                trailing: '',
                child: _LocalData(controller),
              ),
              if (controller.otherKey && account != null)
                SectionCard(
                  icon: Icons.key_outlined,
                  color: cardColor,
                  title: loc.sync_otherKey,
                  trailing: '',
                  child: _OtherKeyForm(controller),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Account form
// ---------------------------------------------------------------------------

class _AccountForm extends StatelessWidget {
  final SyncController controller;

  const _AccountForm(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(loc.sync_accountHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
        FormDropdownField<WebDavPreset>(
          label: loc.sync_preset,
          value: controller.preset,
          items: WebDavPreset.values,
          labelOf: (preset) => webDavPresetLabel(loc, preset),
          onChanged: controller.choosePreset,
        ),
        FormTextField(label: loc.sync_address, controller: controller.addressController, enabled: !controller.busy),
        FormTextField(label: loc.sync_user, controller: controller.userController, enabled: !controller.busy),
        FormTextField(
          label: loc.sync_appPassword,
          controller: controller.appPasswordController,
          enabled: !controller.busy,
          obscure: true,
        ),
        Row(
          spacing: ViewSettings.toolbarSpacing,
          children: [
            ButtonWidget(
              icon: Icons.save_outlined,
              label: loc.sync_saveAccount,
              onPressed: controller.busy ? null : () => _onSavePressed(context),
            ),
            if (controller.editing)
              ButtonWidget(label: loc.common_cancel, onPressed: controller.busy ? null : controller.cancelEditing),
          ],
        ),
      ],
    );
  }

  Future<void> _onSavePressed(BuildContext context) async {
    final result = await withTrustedCertificate(
      context,
      controller.accounts,
      controller.addressController.text,
      controller.saveAccount,
    );
    if (result == null || !context.mounted) return;

    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.sync_accountSaved);
  }
}

// ---------------------------------------------------------------------------
// Account summary
// ---------------------------------------------------------------------------

class _AccountSummary extends StatelessWidget {
  final SyncController controller;
  final WebDavAccount account;

  const _AccountSummary(this.controller, this.account);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final certificate = account.certificateSha256;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        _SummaryLine(label: loc.sync_address, value: account.url.toString()),
        _SummaryLine(label: loc.sync_user, value: account.user),
        if (certificate != null) _SummaryLine(label: loc.sync_certificate, value: certificate),
        Row(
          spacing: ViewSettings.toolbarSpacing,
          children: [
            ButtonWidget(
              icon: Icons.edit_outlined,
              label: loc.sync_changeAccount,
              onPressed: controller.busy ? null : controller.startEditing,
            ),
            ButtonWidget(
              icon: Icons.delete_outline,
              label: loc.sync_removeAccount,
              onPressed: controller.busy ? null : () => _onRemovePressed(context),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _onRemovePressed(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.sync_removeAccountTitle,
      message: loc.sync_removeAccountMessage,
      confirmLabel: loc.sync_removeAccount,
    );
    if (!confirmed) return;

    final result = await controller.removeAccount();
    if (!context.mounted) return;
    showOpResult(context, result, successMessage: loc.sync_accountRemoved);
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: SelectableText(value, style: const TextStyle(fontSize: ViewSettings.fieldFontSize)),
    );
  }
}

// ---------------------------------------------------------------------------
// Server files
// ---------------------------------------------------------------------------

class _ServerFiles extends StatelessWidget {
  final SyncController controller;

  const _ServerFiles(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(loc.sync_serverHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
        Row(
          spacing: ViewSettings.toolbarSpacing,
          children: [
            ButtonWidget(
              icon: Icons.cloud_upload_outlined,
              label: loc.sync_repair,
              onPressed: controller.busy ? null : () => _onRepairPressed(context),
            ),
            ButtonWidget(
              icon: Icons.fact_check_outlined,
              label: loc.sync_check,
              onPressed: controller.busy ? null : () => _onCheckPressed(context),
            ),
          ],
        ),
      ],
    );
  }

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
}

// ---------------------------------------------------------------------------
// Local data
// ---------------------------------------------------------------------------

class _LocalData extends StatelessWidget {
  final SyncController controller;

  const _LocalData(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(loc.sync_localHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
        Row(
          children: [
            ButtonWidget(
              icon: Icons.restore_outlined,
              label: loc.sync_rebuild,
              onPressed: controller.busy ? null : () => _onRebuildPressed(context),
            ),
          ],
        ),
      ],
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

// ---------------------------------------------------------------------------
// Data of another password
// ---------------------------------------------------------------------------

class _OtherKeyForm extends StatelessWidget {
  final SyncController controller;

  const _OtherKeyForm(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(loc.sync_otherKeyWarning, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
        FormTextField(
          label: loc.sync_otherKeyPassword,
          controller: controller.sharedPasswordController,
          enabled: !controller.busy,
          obscure: true,
        ),
        Row(
          children: [
            ButtonWidget(
              icon: Icons.key_outlined,
              label: loc.sync_otherKeyButton,
              onPressed: controller.busy ? null : () => _onJoinPressed(context),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _onJoinPressed(BuildContext context) async {
    final result = await controller.joinOtherKey();
    if (!context.mounted) return;

    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.sync_otherKeyDone);
  }
}

// ---------------------------------------------------------------------------
// Stat tile
// ---------------------------------------------------------------------------

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(ViewSettings.summaryTilePadding),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(ViewSettings.summaryTileRadius),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: ViewSettings.summaryIconSize, color: cs.onSurfaceVariant),
                const SizedBox(width: ViewSettings.summaryIconGap),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: ViewSettings.summaryLabelFontSize, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ViewSettings.summaryValueGap),
            SelectableText(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: ViewSettings.summaryValueFontSize,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
