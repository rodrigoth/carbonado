import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';

class AttentionSection extends StatelessWidget {
  const AttentionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final loc = AppLocalizations.of(context)!;

    return SectionCard(
      icon: Icons.notifications_outlined,
      title: loc.dashboard_attention,
      trailing: '${controller.attentionCount}',
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: Wrap(
        spacing: ViewSettings.toolbarSpacing,
        runSpacing: ViewSettings.toolbarSpacing,
        children: [
          for (final item in controller.unreconciled)
            _AttentionChip(
              leading: AccountBadge(
                item.account,
                size: ViewSettings.attentionBadgeSize,
                iconSize: ViewSettings.attentionBadgeIconSize,
              ),
              label: item.account.name,
              status: loc.transactions_unreconciled(item.count),
              onTap: controller.openAccounts,
            ),
          if (controller.stagedCount > 0)
            _AttentionChip(
              leading: const Icon(Icons.upload_file_outlined, size: ViewSettings.summaryIconSize),
              label: loc.dashboard_stagedRows,
              status: loc.dashboard_stagedCount(controller.stagedCount),
              onTap: controller.openImport,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Attention chip
// ---------------------------------------------------------------------------

class _AttentionChip extends StatelessWidget {
  final Widget leading;
  final String label;
  final String status;
  final VoidCallback onTap;

  const _AttentionChip({required this.leading, required this.label, required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(ViewSettings.summaryTileRadius);

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ViewSettings.attentionChipPaddingHorizontal,
            vertical: ViewSettings.attentionChipPaddingVertical,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ViewSettings.summaryIconGap,
            children: [
              leading,
              Text(
                label,
                style: const TextStyle(fontSize: ViewSettings.tableFontSize, fontWeight: FontWeight.w600),
              ),
              Text(
                status,
                style: TextStyle(fontSize: ViewSettings.tableFontSize, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
