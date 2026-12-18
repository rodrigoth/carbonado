import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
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
  ReconciliationResult? _mismatch;
  String? _errorText;

  @override
  void dispose() {
    _balanceController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final mismatch = _mismatch;
    final errorText = _errorText;

    return AlertDialog(
      title: Text(loc.accounts_reconcileTitle(widget.account.name)),
      content: SizedBox(
        width: ViewSettings.dialogWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormMoneyField(
              label: loc.field_statementBalance,
              controller: _balanceController,
              onChanged: (_) => _clearOutcome(),
            ),
            const SizedBox(height: ViewSettings.fieldGap),
            FormDateField(
              label: loc.field_statementDate,
              controller: _dateController,
              onChanged: (_) => _clearOutcome(),
            ),
            if (mismatch != null) ...[
              const SizedBox(height: ViewSettings.fieldGap),
              FormError(
                loc.accounts_reconcileMismatch(
                  Money.formatCurrency(mismatch.statementBalanceCents),
                  Money.formatCurrency(mismatch.accountBalanceCents),
                  Money.formatCurrency(mismatch.differenceCents),
                ),
              ),
            ],
            if (errorText != null) ...[const SizedBox(height: ViewSettings.fieldGap), FormError(errorText)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.common_cancel)),
        if (mismatch != null)
          OutlinedButton(onPressed: () => _reconcile(adjust: true), child: Text(loc.accounts_addAdjustment)),
        FilledButton(onPressed: () => _reconcile(adjust: false), child: Text(loc.accounts_reconcile)),
      ],
    );
  }

  void _clearOutcome() {
    if (_mismatch == null && _errorText == null) return;

    setState(() {
      _mismatch = null;
      _errorText = null;
    });
  }

  void _reconcile({required bool adjust}) {
    final loc = AppLocalizations.of(context)!;
    final balanceText = _balanceController.text;
    final balanceCents = Money.parseToCents(balanceText);
    if (balanceCents == null) {
      setState(() => _errorText = MoneyStrings.invalidAmount(balanceText));
      return;
    }

    final result = widget.controller.reconcile(
      widget.account,
      statementBalanceCents: balanceCents,
      statementDate: _dateController.text,
      adjust: adjust,
    );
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
}
