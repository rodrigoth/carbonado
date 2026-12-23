import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/category_appearance.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/transactions/transactions_controller.dart';
import 'package:carbonado_gui/view/transactions/widgets/transaction_form_dialog.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class TransactionsContent extends StatelessWidget {
  const TransactionsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TransactionsController>();
    final loc = AppLocalizations.of(context)!;
    final account = controller.selectedAccount;

    if (controller.accounts.isEmpty) {
      return AppPanelBar(child: Center(child: EmptyState(loc.transactions_noAccount)));
    }

    final days = controller.days;

    return AppPanelBar(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (account != null) ...[
            _AccountSummary(account),
            const SizedBox(height: ViewSettings.transactionDayGap),
          ],
          Expanded(
            child: days.isEmpty
                ? Center(child: EmptyState(controller.hasTransactions ? loc.transactions_noMatch : loc.transactions_empty))
                : Scrollbar(
                    controller: controller.scrollController,
                    child: ListView.separated(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                      itemCount: days.length,
                      separatorBuilder: (_, _) => const SizedBox(height: ViewSettings.transactionDayGap),
                      itemBuilder: (_, index) => _DaySection(day: days[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Account summary
// ---------------------------------------------------------------------------

class _AccountSummary extends StatelessWidget {
  final Account account;

  const _AccountSummary(this.account);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final stats = context.watch<TransactionsController>().selectedStats;
    final balance = stats?.balanceCents ?? account.initialBalanceCents;
    final reconciledThrough = account.reconciledThrough;

    return Container(
      padding: const EdgeInsets.all(ViewSettings.categorySectionPadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
      ),
      child: Row(
        children: [
          AccountBadge(
            account,
            size: ViewSettings.categoryTileBadgeSize,
            iconSize: ViewSettings.categoryTileIconSize,
          ),
          const SizedBox(width: ViewSettings.headerIconGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  style: const TextStyle(fontSize: ViewSettings.titleFontSize, fontWeight: FontWeight.w600),
                ),
                TableText(account.note, style: TextStyle(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TableText(
                loc.transactions_unreconciled(stats?.unreconciledCount ?? 0),
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              TableText(
                reconciledThrough == null
                    ? ''
                    : loc.transactions_reconciledThrough(DayDate.formatFr(reconciledThrough)),
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(width: ViewSettings.categorySectionGap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                loc.transactions_balance,
                style: TextStyle(fontSize: ViewSettings.summaryLabelFontSize, color: cs.onSurfaceVariant),
              ),
              Text(
                Money.formatCurrency(balance),
                style: TextStyle(
                  fontSize: ViewSettings.summaryValueFontSize,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: balance < 0 ? cs.error : cs.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Day section
// ---------------------------------------------------------------------------

class _DaySection extends StatelessWidget {
  final TransactionDay day;

  const _DaySection({required this.day});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final transactions = day.transactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ViewSettings.transactionRowPaddingHorizontal,
            vertical: ViewSettings.transactionDayHeaderPadding,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMMMMEEEEd().format(DateTime.fromMillisecondsSinceEpoch(day.dateMs, isUtc: true)),
                  style: TextStyle(
                    fontSize: ViewSettings.labelFontSize,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              MoneyText(day.totalCents, colorPositive: true),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: ViewSettings.panelBorderAlpha)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < transactions.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                _TransactionRow(transaction: transactions[index]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Transaction row
// ---------------------------------------------------------------------------

class _TransactionRow extends StatefulWidget {
  final Transaction transaction;

  const _TransactionRow({required this.transaction});

  @override
  State<_TransactionRow> createState() => _TransactionRowState();
}

class _TransactionRowState extends State<_TransactionRow> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<TransactionsController>();
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final transaction = widget.transaction;
    final locked = controller.isLocked(transaction);
    final kind = _kindLabel(controller, loc);
    final title = transaction.payee.isEmpty ? kind : transaction.payee;
    final details = [
      if (controller.selectedAccount == null) _accountOf(controller).name,
      if (transaction.payee.isNotEmpty) kind,
      transaction.notes,
      _budgetMonthLabel(controller, loc),
    ].where((text) => text.isNotEmpty).join(' · ');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onEditPressed,
        child: Container(
          color: _hovering ? cs.surfaceContainerLow : null,
          padding: const EdgeInsets.symmetric(
            horizontal: ViewSettings.transactionRowPaddingHorizontal,
            vertical: ViewSettings.transactionRowPaddingVertical,
          ),
          child: Row(
            children: [
              _buildBadge(controller),
              const SizedBox(width: ViewSettings.transactionRowGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TableText(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (details.isNotEmpty)
                      TableText(
                        details,
                        style: TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (_hovering)
                RowActions([
                  RowAction(icon: Icons.edit_outlined, tooltip: loc.common_edit, onPressed: _onEditPressed),
                  RowAction(
                    icon: Icons.lock_open_outlined,
                    tooltip: loc.transactions_unlock,
                    visible: locked,
                    onPressed: _onUnlockPressed,
                  ),
                  RowAction(
                    icon: Icons.delete_outline,
                    tooltip: locked ? loc.transactions_locked : loc.common_delete,
                    onPressed: locked ? null : _onDeletePressed,
                  ),
                ])
              else if (locked)
                Tooltip(
                  message: loc.transactions_locked,
                  child: Icon(Icons.lock_outline, size: ViewSettings.rowActionSize, color: cs.onSurfaceVariant),
                ),
              const SizedBox(width: ViewSettings.transactionRowGap),
              SizedBox(
                width: ViewSettings.transactionAmountWidth,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: MoneyText(transaction.amountCents, bold: true, colorPositive: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(TransactionsController controller) {
    final transaction = widget.transaction;
    final other = controller.accountById(transaction.transferAccountId);
    if (other != null) return AccountBadge(other);

    final category = controller.categoryById(transaction.categoryId);
    if (category != null) return CategoryBadge(category);

    return AccountBadge(_accountOf(controller));
  }

  Account _accountOf(TransactionsController controller) => controller.accountById(widget.transaction.accountId)!;

  String _kindLabel(TransactionsController controller, AppLocalizations loc) {
    final transaction = widget.transaction;
    final other = controller.accountById(transaction.transferAccountId);
    if (other != null) {
      return transaction.amountCents < 0 ? loc.transactions_transferTo(other.name) : loc.transactions_transferFrom(other.name);
    }

    return controller.categoryById(transaction.categoryId)?.name ?? '';
  }

  String _budgetMonthLabel(TransactionsController controller, AppLocalizations loc) {
    final transaction = widget.transaction;
    final month = controller.budgetMonthOf(transaction);
    final date = DateTime.fromMillisecondsSinceEpoch(transaction.dateOccurred, isUtc: true);
    if (month.year == date.year && month.month == date.month) return '';

    return loc.transactions_budgetMonth(DateFormat.yMMMM().format(DateTime(month.year, month.month)));
  }

  void _onEditPressed() {
    final controller = context.read<TransactionsController>();
    showFormDialog(
      context,
      dialog: TransactionFormDialog(
        controller: controller,
        account: _accountOf(controller),
        transaction: widget.transaction,
      ),
      successMessage: AppLocalizations.of(context)!.transactions_updated,
    );
  }

  void _onUnlockPressed() {
    showOpResult(
      context,
      context.read<TransactionsController>().unlock(widget.transaction),
      successMessage: AppLocalizations.of(context)!.transactions_unlocked,
    );
  }

  Future<void> _onDeletePressed() async {
    final controller = context.read<TransactionsController>();
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.transactions_delete,
      message: widget.transaction.isTransfer ? loc.transactions_deleteTransferConfirm : loc.transactions_deleteConfirm,
      confirmLabel: loc.common_delete,
    );
    if (!mounted || !confirmed) return;

    showOpResult(context, controller.delete(widget.transaction), successMessage: loc.transactions_deleted);
  }
}
