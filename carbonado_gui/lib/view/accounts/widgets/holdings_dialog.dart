import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/deposit_status.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_gui/view/accounts/holdings_controller.dart';
import 'package:carbonado_gui/view/accounts/widgets/holding_form_dialog.dart';
import 'package:carbonado_gui/view/accounts/widgets/sell_dialog.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/risk_pill.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class HoldingsDialog extends StatefulWidget {
  final AccountsController accountsController;
  final Account account;

  const HoldingsDialog({super.key, required this.accountsController, required this.account});

  @override
  State<HoldingsDialog> createState() => _HoldingsDialogState();
}

class _HoldingsDialogState extends State<HoldingsDialog> {
  late final HoldingsController _controller = HoldingsController(
    account: widget.account,
    accountsController: widget.accountsController,
  )..init();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final errorText = _controller.errorText;
        final warningText = _controller.warningText;

        return AlertDialog(
          title: _buildTitle(loc),
          content: SizedBox(
            width: ViewSettings.holdingsDialogWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ViewSettings.fieldGap,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ViewSettings.fieldGap,
                      children: [
                        _AccountDetails(_controller),
                        for (final locked in _controller.lockedMonths)
                          FormError(
                            isWarning: true,
                            InvestmentStrings.lockedMonth(
                              locked.accountName,
                              monthLabel(locked.month),
                              Money.formatCurrency(locked.balanceCents),
                              Money.formatCurrency(locked.holdingsCents),
                            ),
                          ),
                        _buildTable(loc),
                        _buildLinks(loc),
                      ],
                    ),
                  ),
                ),
                _buildBalance(loc),
                if (warningText != null) FormError(warningText, isWarning: true),
                if (errorText != null) FormError(errorText),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: _onClosePressed, child: Text(loc.common_close)),
            FilledButton(onPressed: _controller.balance == null ? null : _onSavePressed, child: Text(loc.common_save)),
          ],
        );
      },
    );
  }

  Widget _buildTitle(AppLocalizations loc) {
    return Row(
      children: [
        Expanded(child: Text(loc.holdings_title(widget.account.name))),
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<BudgetMonth>(
            value: _controller.month,
            items: _controller.months,
            labelOf: monthLabel,
            onChanged: _onMonthSelected,
            icon: Icons.calendar_month,
          ),
        ),
      ],
    );
  }

  Widget _buildTable(AppLocalizations loc) {
    return FlexTable(
      expand: false,
      emptyText: loc.holdings_empty,
      columns: [
        FlexColumn(loc.holdings_column, flex: 3),
        FlexColumn(loc.field_assetClass, flex: 2),
        FlexColumn(loc.holdings_riskColumn, width: ViewSettings.holdingRiskWidth),
        FlexColumn(
          shortMonthLabel(_controller.month.previous()),
          width: ViewSettings.holdingAmountWidth,
          alignEnd: true,
        ),
        FlexColumn(shortMonthLabel(_controller.month), width: ViewSettings.holdingAmountWidth, alignEnd: true),
        const FlexColumn('', width: ViewSettings.holdingActionsWidth, alignEnd: true),
      ],
      rows: [for (final row in _controller.rows) _buildRow(loc, row)],
    );
  }

  FlexTableRow _buildRow(AppLocalizations loc, HoldingRow row) {
    final previousCents = row.previousCents;

    return FlexTableRow([
      Row(
        spacing: ViewSettings.titleGap,
        children: [
          Flexible(child: TableText(row.investment.name)),
          if (row.isSold) StatusPill(loc.holdings_sold),
        ],
      ),
      TableText(assetClassLabel(row.investment.assetClass)),
      RiskPill(row.investment.assetClass),
      if (previousCents == null) const TableText('') else MoneyText(previousCents),
      TextField(
        controller: row.amountController,
        onChanged: (_) => _controller.onAmountChanged(),
        textAlign: TextAlign.end,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [patternFormatter(Money.positiveInputPattern)],
        style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
        decoration: fieldDecoration(),
      ),
      RowActions([
        if (_controller.canSell(row))
          RowAction(icon: Icons.sell_outlined, tooltip: loc.holdings_sell, onPressed: () => _onSellPressed(row)),
        RowAction(icon: Icons.edit_outlined, tooltip: loc.holdings_edit, onPressed: () => _openForm(row)),
        RowAction(icon: Icons.delete_outline, tooltip: loc.holdings_delete, onPressed: () => _onDeletePressed(row)),
      ]),
    ]);
  }

  Widget _buildLinks(AppLocalizations loc) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () => _openForm(null),
          icon: const Icon(Icons.add, size: ViewSettings.rowActionSize),
          label: Text(loc.holdings_add),
        ),
        if (_controller.hasSold || _controller.showsSold)
          TextButton(
            onPressed: _onToggleSoldPressed,
            child: Text(_controller.showsSold ? loc.holdings_hideSold : loc.holdings_showSold),
          ),
      ],
    );
  }

  Widget _buildBalance(AppLocalizations loc) {
    final balance = _controller.balance;
    if (balance == null) return const SizedBox.shrink();

    final missingCount = _controller.missingCount;
    final adjustmentCents = balance.adjustmentCents;
    final adjustment = Money.formatCurrency(adjustmentCents);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ViewSettings.categoryTileTextGap,
      children: [
        Text(loc.holdings_currentBalance(Money.formatCurrency(balance.currentBalanceCents))),
        Text(
          loc.holdings_newBalance(
            Money.formatCurrency(balance.newBalanceCents),
            adjustmentCents > 0 ? '+$adjustment' : adjustment,
          ),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        if (missingCount > 0) FormHelpText(loc.holdings_missing(missingCount)),
      ],
    );
  }

  Future<bool> _confirmDiscard({required bool hasEdits}) async {
    if (!hasEdits) return true;

    final loc = AppLocalizations.of(context)!;

    return showConfirmDialog(
      context,
      title: loc.holdings_discardTitle,
      message: loc.holdings_discardMessage,
      confirmLabel: loc.holdings_discard,
    );
  }

  Future<void> _onMonthSelected(BudgetMonth month) async {
    final confirmed = await _confirmDiscard(hasEdits: _controller.hasEdits);
    if (!mounted || !confirmed) return;

    _controller.selectMonth(month);
  }

  Future<void> _onClosePressed() async {
    final confirmed = await _confirmDiscard(hasEdits: _controller.hasEdits);
    if (!mounted || !confirmed) return;

    Navigator.pop(context);
  }

  void _onSavePressed() {
    final result = _controller.save();
    if (result.ok) Navigator.pop(context, result);
  }

  void _openForm(HoldingRow? row) {
    showDialog<void>(
      context: context,
      builder: (_) => HoldingFormDialog(controller: _controller, holding: row?.investment),
    );
  }

  Future<void> _onToggleSoldPressed() async {
    final confirmed = await _confirmDiscard(hasEdits: _controller.showsSold && _controller.hasSoldEdits);
    if (!mounted || !confirmed) return;

    _controller.toggleSold();
  }

  Future<void> _onSellPressed(HoldingRow row) async {
    final confirmed = await _confirmDiscard(hasEdits: _controller.hasEditsForSale(row));
    if (!mounted || !confirmed) return;

    await showDialog<void>(
      context: context,
      builder: (_) => SellDialog(controller: _controller, row: row),
    );
  }

  Future<void> _onDeletePressed(HoldingRow row) async {
    final loc = AppLocalizations.of(context)!;
    final message = loc.holdings_deleteConfirm(row.investment.name);
    final confirmed = await showConfirmDialog(
      context,
      title: loc.holdings_delete,
      message: _controller.canSell(row) ? '$message ${loc.holdings_deleteSellHint}' : message,
      confirmLabel: loc.common_delete,
    );
    if (!mounted || !confirmed) return;

    _controller.delete(row.investment);
  }
}

// ---------------------------------------------------------------------------
// Account details
// ---------------------------------------------------------------------------

class _AccountDetails extends StatelessWidget {
  final HoldingsController controller;

  const _AccountDetails(this.controller);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final account = controller.account;
    final type = account.accountType;
    final place = accountPlace(account);
    final explanation = type == null ? null : accountTypeExplanation(loc, type);
    final deposits = controller.deposits;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ViewSettings.categoryTileTextGap,
      children: [
        if (place.isNotEmpty) Text(place, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (explanation != null) FormHelpText(explanation),
        if (deposits != null) ..._buildDeposits(context, loc, deposits),
      ],
    );
  }

  List<Widget> _buildDeposits(BuildContext context, AppLocalizations loc, DepositStatus status) {
    final isOver = status.remainingCents < 0;
    final counted = Money.formatCurrency(status.countedCents);
    final limit = Money.formatCurrency(status.limitCents);
    final room = isOver
        ? InvestmentStrings.depositOver(Money.formatCurrency(-status.remainingCents))
        : InvestmentStrings.depositLeft(Money.formatCurrency(status.remainingCents));

    return [
      const SizedBox(height: ViewSettings.categoryTileTextGap),
      Text(
        status.countedCents == status.depositsCents
            ? loc.holdings_deposits(counted, limit, room)
            : loc.holdings_depositsShared(counted, limit, room, Money.formatCurrency(status.depositsCents)),
        style: TextStyle(color: isOver ? Theme.of(context).colorScheme.error : null),
      ),
      Text(_fiveYearsText(loc, status)),
      FormHelpText(loc.holdings_depositsHelp),
      if (status.needsPriorDeposits) FormHelpText(InvestmentStrings.priorDepositsNeeded),
      if (status.needsOwner) FormHelpText(InvestmentStrings.depositOwnerNeeded),
    ];
  }

  String _fiveYearsText(AppLocalizations loc, DepositStatus status) {
    final openingDate = status.account.openingDate;
    final date = status.fiveYearDate;
    final months = status.monthsToFiveYears;
    if (openingDate == null || date == null || months == null) return loc.holdings_openingDateMissing;

    return loc.holdings_fiveYears(
      DayDate.formatFr(openingDate),
      DayDate.formatFr(date),
      months == 0 ? InvestmentStrings.fiveYearsReached : InvestmentStrings.fiveYearsIn(months),
    );
  }
}
