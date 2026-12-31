import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/asset_split_parser.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/asset_class_appearance.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class ReconcileDialog extends StatefulWidget {
  final AccountsController controller;
  final Account account;

  const ReconcileDialog({super.key, required this.controller, required this.account});

  @override
  State<ReconcileDialog> createState() => _ReconcileDialogState();
}

class _ReconcileDialogState extends State<ReconcileDialog> {
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _dateController = TextEditingController(text: todayDate());
  late final Map<AssetClass, TextEditingController> _classControllers = {
    if (widget.account.assetSplit.isMixed)
      for (final amount in widget.account.assetSplit.amounts) amount.assetClass: TextEditingController(),
  };
  late bool _isByClass = widget.account.assetSplit.isMixed;
  ReconciliationResult? _mismatch;
  String? _errorText;

  @override
  void dispose() {
    _balanceController.dispose();
    _dateController.dispose();
    for (final controller in _classControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final mismatch = _mismatch;
    final errorText = _errorText;

    return AlertDialog(
      scrollable: true,
      title: Text(loc.accounts_reconcileTitle(widget.account.name)),
      content: SizedBox(
        width: ViewSettings.dialogWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_classControllers.isNotEmpty) ...[
              FormToggleField(
                label: loc.accounts_amountPerClass,
                value: _isByClass,
                onChanged: _onByClassChanged,
              ),
              const SizedBox(height: ViewSettings.fieldGap),
            ],
            if (_isByClass)
              ..._buildClasses(context)
            else ...[
              _AmountRow(
                badge: AccountBadge(widget.account),
                label: loc.field_statementBalance,
                currentCents: widget.controller.statsOf(widget.account).balanceCents,
                controller: _balanceController,
                allowNegative: true,
                onChanged: (_) => _clearOutcome(),
              ),
              const SizedBox(height: ViewSettings.fieldGap),
            ],
            FormDateField(
              label: loc.field_statementDate,
              controller: _dateController,
              onChanged: (_) => _clearOutcome(),
            ),
            if (mismatch != null) ...[
              const SizedBox(height: ViewSettings.fieldGap),
              _MismatchPanel(result: mismatch, isInvestment: !widget.account.onBudget),
            ],
            if (errorText != null) ...[const SizedBox(height: ViewSettings.fieldGap), FormError(errorText)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_cancel)),
        if (mismatch != null)
          OutlinedButton(onPressed: () => _reconcile(adjust: true), child: Text(loc.accounts_addAdjustment)),
        FilledButton(
          onPressed: mismatch == null ? () => _reconcile(adjust: false) : null,
          child: Text(loc.accounts_reconcile),
        ),
      ],
    );
  }

  List<Widget> _buildClasses(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final balanceCents = widget.controller.statsOf(widget.account).balanceCents;

    return [
      for (final share in widget.account.assetSplit.allocate(balanceCents))
        if (_classControllers[share.assetClass] case final controller?) ...[
          _AmountRow(
            badge: AssetClassBadge(share.assetClass),
            label: AssetStrings.nameOf(share.assetClass),
            currentCents: share.cents,
            controller: controller,
            onChanged: (_) => _clearOutcome(),
          ),
          const SizedBox(height: ViewSettings.assetClassRowGap),
        ],
      Align(
        alignment: Alignment.centerRight,
        child: TableText(
          loc.accounts_total(Money.formatCurrency(_classTotalCents)),
          style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ),
      const SizedBox(height: ViewSettings.fieldGap),
    ];
  }

  int get _classTotalCents =>
      _classControllers.values.fold(0, (sum, controller) => sum + _centsOf(controller));

  int _centsOf(TextEditingController controller) => Money.parseToCents(controller.text) ?? 0;

  void _onByClassChanged(bool isByClass) {
    _clearOutcome();
    setState(() => _isByClass = isByClass);
  }

  void _clearOutcome() {
    setState(() {
      _mismatch = null;
      _errorText = null;
    });
  }

  void _reconcile({required bool adjust}) {
    final loc = AppLocalizations.of(context)!;
    final result = _isByClass ? _reconcileClasses(adjust: adjust) : _reconcileTotal(adjust: adjust);
    final summary = result.data;
    if (summary == null) {
      setState(() {
        _mismatch = null;
        _errorText = result.message ?? loc.common_actionFailed;
      });
      return;
    }
    if (summary.isReconciled) {
      Navigator.pop(context, summary);
      return;
    }

    setState(() {
      _mismatch = summary;
      _errorText = null;
    });
  }

  OpResult<ReconciliationResult> _reconcileTotal({required bool adjust}) {
    final balanceText = _balanceController.text;
    final balanceCents = Money.parseToCents(balanceText);
    if (balanceCents == null) {
      return OpResult.fail(code: OpErrorCode.invalidValue, message: MoneyStrings.invalidAmount(balanceText));
    }

    return widget.controller.reconcile(
      widget.account,
      statementBalanceCents: balanceCents,
      statementDate: _dateController.text,
      adjust: adjust,
    );
  }

  OpResult<ReconciliationResult> _reconcileClasses({required bool adjust}) => widget.controller.reconcileClasses(
    widget.account,
    assetAmounts: [
      for (final MapEntry(key: assetClass, value: controller) in _classControllers.entries)
        AssetSplitParser.entryOf(assetClass, _centsOf(controller)),
    ],
    statementDate: _dateController.text,
    adjust: adjust,
  );
}

// ---------------------------------------------------------------------------
// Amount of the statement, or of one asset class
// ---------------------------------------------------------------------------

class _AmountRow extends StatelessWidget {
  final Widget badge;
  final String label;
  final int currentCents;
  final TextEditingController controller;
  final bool allowNegative;
  final ValueChanged<String> onChanged;

  const _AmountRow({
    required this.badge,
    required this.label,
    required this.currentCents,
    required this.controller,
    this.allowNegative = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Row(
      children: [
        badge,
        const SizedBox(width: ViewSettings.headerIconGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TableText(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              TableText(
                loc.accounts_reconcileCurrent(Money.formatCurrency(currentCents)),
                style: TextStyle(
                  fontSize: ViewSettings.tableHeaderFontSize,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: ViewSettings.tableCellGap),
        FormTextField(
          controller: controller,
          width: ViewSettings.assetClassAmountWidth,
          allowedPattern: allowNegative ? Money.inputPattern : Money.positiveInputPattern,
          keyboardType: TextInputType.numberWithOptions(decimal: true, signed: allowNegative),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Difference between the statement and the account
// ---------------------------------------------------------------------------

class _MismatchPanel extends StatelessWidget {
  final ReconciliationResult result;
  final bool isInvestment;

  const _MismatchPanel({required this.result, required this.isInvestment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(ViewSettings.summaryTilePadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(ViewSettings.summaryTileRadius),
        border: Border.all(color: isInvestment ? cs.outlineVariant : cs.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.summaryValueGap,
        children: [
          _buildLine(loc.accounts_reconcileStatement, MoneyText(result.statementBalanceCents)),
          _buildLine(loc.accounts_reconcileAccount, MoneyText(result.accountBalanceCents)),
          const Divider(height: 1),
          _buildLine(
            loc.accounts_reconcileDifference,
            MoneyText(result.differenceCents, bold: true, colorPositive: isInvestment, colorNegative: true),
          ),
          Text(
            isInvestment ? loc.accounts_reconcileGain : loc.accounts_reconcileMismatch,
            style: TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(String label, Widget amount) => Row(
    children: [
      Expanded(child: TableText(label)),
      amount,
    ],
  );
}
