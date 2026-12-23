import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_gui/view/transactions/transactions_controller.dart';

class TransferFormDialog extends StatefulWidget {
  final TransactionsController controller;
  final Account account;

  const TransferFormDialog({super.key, required this.controller, required this.account});

  @override
  State<TransferFormDialog> createState() => _TransferFormDialogState();
}

class _TransferFormDialogState extends State<TransferFormDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController(text: todayDate());
  final TextEditingController _payeeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _monthController = TextEditingController();
  late final Account _other = widget.controller.accounts.firstWhere((account) => account != widget.account);
  late Account _from = widget.account.onBudget ? widget.account : _other;
  late Account _to = widget.account.onBudget ? _other : widget.account;

  bool get _allowsPayee => _from.onBudget && _to.onBudget;

  @override
  void dispose() {
    _amountController.dispose();
    _dateController.dispose();
    _payeeController.dispose();
    _notesController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final accounts = widget.controller.accounts;

    return FormDialog(
      title: loc.transactions_addTransfer,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        FormDropdownField<Account>(
          label: loc.field_from,
          value: _from,
          items: accounts,
          labelOf: (account) => account.name,
          onChanged: (account) => setState(() => _from = account),
          icon: Icons.north_east,
        ),
        FormDropdownField<Account>(
          label: loc.field_to,
          value: _to,
          items: accounts,
          labelOf: (account) => account.name,
          onChanged: (account) => setState(() => _to = account),
          icon: Icons.south_west,
        ),
        FormMoneyField(
          label: loc.field_amount,
          controller: _amountController,
          hint: loc.field_transferAmountHint,
          allowNegative: false,
        ),
        FormDateField(label: loc.field_date, controller: _dateController),
        if (_allowsPayee) FormTextField(label: loc.field_payee, controller: _payeeController),
        FormTextField(label: loc.field_notes, controller: _notesController),
        FormMonthField(label: loc.field_budgetMonth, controller: _monthController, hint: loc.field_budgetMonthHint),
      ],
    );
  }

  OpResult<Object?> _submit() {
    final amountText = _amountController.text;
    final amountCents = Money.parseToCents(amountText);
    if (amountCents == null) return invalidForm(MoneyStrings.invalidAmount(amountText));

    final month = _monthController.text.trim();

    return widget.controller.createTransfer(
      from: _from,
      to: _to,
      amountCents: amountCents,
      date: _dateController.text.trim(),
      payee: _allowsPayee ? _payeeController.text : '',
      notes: _notesController.text,
      budgetMonth: month.isEmpty ? null : month,
    );
  }
}
