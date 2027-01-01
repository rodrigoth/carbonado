import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_gui/view/accounts/widgets/account_form_dialog.dart';
import 'package:carbonado_gui/view/accounts/widgets/asset_classes_dialog.dart';
import 'package:carbonado_gui/view/accounts/widgets/performance_dialog.dart';
import 'package:carbonado_gui/view/accounts/widgets/reconcile_dialog.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/snack_widget.dart';

class AccountsContent extends StatelessWidget {
  const AccountsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountsController>();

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
              const _BudgetSection(onBudget: true),
              const _BudgetSection(onBudget: false),
              if (controller.archived.isNotEmpty) const _ArchivedSection(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Budget section
// ---------------------------------------------------------------------------

class _BudgetSection extends StatelessWidget {
  final bool onBudget;

  const _BudgetSection({required this.onBudget});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final accounts = controller.ofBudget(onBudget: onBudget);
    final group = onBudget ? loc.accounts_onBudgetSection : loc.accounts_offBudgetSection;

    return TileSection(
      tileWidth: ViewSettings.accountTileWidth,
      icon: onBudget ? Icons.account_balance_wallet_outlined : Icons.savings_outlined,
      title: loc.accounts_sectionTitle(group, accounts.length),
      trailing: loc.accounts_total(Money.formatCurrency(controller.totalOf(onBudget: onBudget))),
      tiles: [
        for (final account in accounts) _AccountTile(account),
        AddTile(
          width: ViewSettings.accountTileWidth,
          height: ViewSettings.accountTileHeight,
          label: loc.accounts_add,
          onTap: () => _onAddPressed(context),
        ),
      ],
    );
  }

  void _onAddPressed(BuildContext context) {
    showFormDialog(
      context,
      dialog: AccountFormDialog(controller: context.read<AccountsController>(), initialOnBudget: onBudget),
      successMessage: AppLocalizations.of(context)!.accounts_created,
    );
  }
}

// ---------------------------------------------------------------------------
// Archived section
// ---------------------------------------------------------------------------

class _ArchivedSection extends StatelessWidget {
  const _ArchivedSection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final accounts = context.watch<AccountsController>().archived;

    return TileSection(
      tileWidth: ViewSettings.accountTileWidth,
      icon: Icons.archive_outlined,
      title: loc.accounts_sectionTitle(loc.accounts_archivedSection, accounts.length),
      trailing: '',
      tiles: [for (final account in accounts) _AccountTile(account)],
    );
  }
}

// ---------------------------------------------------------------------------
// Account tile
// ---------------------------------------------------------------------------

class _AccountTile extends StatefulWidget {
  final Account account;

  const _AccountTile(this.account);

  @override
  State<_AccountTile> createState() => _AccountTileState();
}

class _AccountTileState extends State<_AccountTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final account = widget.account;
    final closingDay = account.closingDay;
    final balance = context.read<AccountsController>().statsOf(account).balanceCents;

    return TileFrame(
      width: ViewSettings.accountTileWidth,
      height: ViewSettings.accountTileHeight,
      borderColor: _hovering
          ? AccountAppearance.colorOf(account.colorValue)
          : cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha),
      onHover: (hovering) => setState(() => _hovering = hovering),
      onTap: () => context.read<AccountsController>().openTransactions(account),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccountBadge(
                account,
                size: ViewSettings.categoryTileBadgeSize,
                iconSize: ViewSettings.categoryTileIconSize,
              ),
              const Spacer(),
              if (_hovering)
                RowActions([
                  if (!account.onBudget)
                    RowAction(
                      icon: Icons.show_chart,
                      tooltip: loc.accounts_performance,
                      onPressed: _onPerformancePressed,
                    ),
                  if (!account.onBudget && !account.archived)
                    RowAction(
                      icon: Icons.pie_chart_outline,
                      tooltip: loc.accounts_assetClasses,
                      onPressed: _onAssetClassesPressed,
                    ),
                  if (!account.archived)
                    RowAction(
                      icon: Icons.fact_check_outlined,
                      tooltip: loc.accounts_reconcile,
                      onPressed: _onReconcilePressed,
                    ),
                  RowAction(icon: Icons.edit_outlined, tooltip: loc.accounts_edit, onPressed: _onEditPressed),
                  if (account.archived)
                    RowAction(
                      icon: Icons.unarchive_outlined,
                      tooltip: loc.accounts_restore,
                      onPressed: _onRestorePressed,
                    )
                  else
                    RowAction(
                      icon: Icons.archive_outlined,
                      tooltip: loc.accounts_archive,
                      onPressed: _onArchivePressed,
                    ),
                  RowAction(icon: Icons.delete_outline, tooltip: loc.common_delete, onPressed: _onDeletePressed),
                ])
              else if (closingDay != null)
                Tooltip(
                  message: loc.accounts_closesOn(closingDay),
                  child: Icon(Icons.event_outlined, size: ViewSettings.rowActionSize, color: cs.primary),
                ),
            ],
          ),
          const SizedBox(height: ViewSettings.categoryTileSectionGap),
          TableText(account.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: ViewSettings.categoryTileTextGap),
          TableText(account.note, style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: ViewSettings.accountBalanceGap),
          Text(
            Money.formatCurrency(balance),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ViewSettings.summaryValueFontSize,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: balance < 0 ? cs.error : null,
            ),
          ),
          const Spacer(),
          const Divider(height: ViewSettings.categoryTileSectionGap),
          _buildStats(context),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final stats = context.read<AccountsController>().statsOf(widget.account);
    final lastUsed = stats.lastUsedMs;
    final lastImported = stats.lastImportedMs;
    final reconciledThrough = widget.account.reconciledThrough;
    final usage = lastUsed == null
        ? loc.accounts_transactions(stats.transactionCount)
        : loc.accounts_usage(
            loc.accounts_transactions(stats.transactionCount),
            loc.accounts_lastUsed(DayDate.daysSince(lastUsed)),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatRow(
          context,
          loc.accounts_reconciledThroughLabel,
          reconciledThrough == null ? '' : DayDate.format(reconciledThrough),
        ),
        const SizedBox(height: ViewSettings.categoryTileTextGap),
        _buildStatRow(context, loc.accounts_unreconciledLabel, stats.unreconciledCount.toString()),
        if (lastImported != null) ...[
          const SizedBox(height: ViewSettings.categoryTileTextGap),
          _buildStatRow(context, loc.accounts_lastImportedLabel, DayDate.format(lastImported)),
        ],
        const SizedBox(height: ViewSettings.categoryTileTextGap),
        TableText(
          usage,
          style: TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: TableText(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }

  void _onPerformancePressed() {
    final account = widget.account;
    final result = context.read<AccountsController>().performanceOf(account);
    final performance = result.data;
    if (performance == null) {
      showOpResult(context, result);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (_) => PerformanceDialog(accountName: account.name, performance: performance),
    );
  }

  void _onAssetClassesPressed() {
    showFormDialog(
      context,
      dialog: AssetClassesDialog(controller: context.read<AccountsController>(), account: widget.account),
      successMessage: AppLocalizations.of(context)!.accounts_updated,
    );
  }

  void _onEditPressed() {
    showFormDialog(
      context,
      dialog: AccountFormDialog(controller: context.read<AccountsController>(), account: widget.account),
      successMessage: AppLocalizations.of(context)!.accounts_updated,
    );
  }

  Future<void> _onReconcilePressed() async {
    final controller = context.read<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final account = widget.account;
    final result = await showDialog<ReconciliationResult>(
      context: context,
      builder: (_) => ReconcileDialog(controller: controller, account: account),
    );
    if (result == null || !mounted) return;

    final message = result.adjustmentCents == 0
        ? loc.accounts_reconciled(account.name, result.lockedCount)
        : loc.accounts_reconciledAdjusted(
            account.name,
            result.lockedCount,
            Money.formatCurrency(result.adjustmentCents),
          );
    SnackWidget.show(context, message);
  }

  Future<void> _onArchivePressed() async {
    final controller = context.read<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.accounts_archive,
      message: loc.accounts_archiveConfirm(widget.account.name),
      confirmLabel: loc.common_archive,
    );
    if (!mounted || !confirmed) return;

    showOpResult(context, controller.archive(widget.account), successMessage: loc.accounts_archived);
  }

  void _onRestorePressed() {
    showOpResult(
      context,
      context.read<AccountsController>().restore(widget.account),
      successMessage: AppLocalizations.of(context)!.accounts_restored,
    );
  }

  Future<void> _onDeletePressed() async {
    final controller = context.read<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.accounts_delete,
      message: loc.accounts_deleteConfirm(widget.account.name),
      confirmLabel: loc.common_delete,
    );
    if (!mounted || !confirmed) return;

    showOpResult(context, controller.delete(widget.account), successMessage: loc.accounts_deleted);
  }
}
