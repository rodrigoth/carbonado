import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_account_section.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_maintenance_section.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_other_key_section.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class SyncContent extends StatelessWidget {
  const SyncContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();
    final loc = AppLocalizations.of(context)!;

    return AppPanelBar(
      child: Scrollbar(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.categorySectionPadding,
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
              SyncAccountSection(controller),
              if (controller.otherKey && controller.account != null) SyncOtherKeySection(controller),
              SyncMaintenanceSection(controller),
            ],
          ),
        ),
      ),
    );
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
