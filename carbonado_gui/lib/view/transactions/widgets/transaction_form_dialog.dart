import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_gui/view/transactions/transactions_controller.dart';

class TransactionFormDialog extends StatefulWidget {
  final TransactionsController controller;
  final Account account;
  final Transaction? transaction;

  const TransactionFormDialog({super.key, required this.controller, required this.account, this.transaction});

  @override
  State<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends State<TransactionFormDialog> {
  late final Transaction? _original = widget.transaction;
  late final String _originalDate = _original == null ? todayDate() : DayDate.formatFr(_original.dateOccurred);
  late final String _originalMonth = _original == null
      ? ''
      : BudgetMonth(year: _original.budgetYear, month: _original.budgetMonth).formatFr();
  late final TextEditingController _amountController = TextEditingController(
    text: _original == null ? '' : Money.format(_original.amountCents),
  );
  late final TextEditingController _dateController = TextEditingController(text: _originalDate);
  late final TextEditingController _payeeController = TextEditingController(text: _original?.payee ?? '');
  late final TextEditingController _notesController = TextEditingController(text: _original?.notes ?? '');
  late final TextEditingController _monthController = TextEditingController(text: _originalMonth);
  late Category? _category = widget.controller.categoryById(_original?.categoryId);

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
    final original = _original;
    final locked = original != null && widget.controller.isLocked(original);
    final allowsCategory = original == null ? widget.account.onBudget : widget.controller.allowsCategory(original);

    return FormDialog(
      title: original == null ? loc.transactions_addTo(widget.account.name) : loc.transactions_edit,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        if (locked) Text(loc.transactions_lockedNotice),
        FormMoneyField(
          label: loc.field_amount,
          controller: _amountController,
          hint: loc.field_amountHint,
          enabled: !locked,
        ),
        FormDateField(label: loc.field_date, controller: _dateController, enabled: !locked),
        if (allowsCategory)
          FormDropdownField<Category>(
            label: loc.field_category,
            value: _category,
            items: widget.controller.categoryChoices(_original?.categoryId),
            labelOf: (category) => category.name,
            groupOf: (category) => categoryTypeLabel(loc, category.type),
            onChanged: (category) => setState(() => _category = category),
            icon: Icons.category_outlined,
          ),
        FormTextField(label: loc.field_payee, controller: _payeeController),
        FormTextField(label: loc.field_notes, controller: _notesController),
        FormMonthField(
          label: loc.field_budgetMonth,
          controller: _monthController,
          hint: loc.field_budgetMonthHint,
          clearable: original == null,
        ),
      ],
    );
  }

  OpResult<Object?> _submit() {
    final amountText = _amountController.text;
    final amountCents = Money.parseToCents(amountText);
    if (amountCents == null) return invalidForm(MoneyStrings.invalidAmount(amountText));

    final date = _dateController.text.trim();
    final month = _monthController.text.trim();
    final original = _original;
    if (original == null) {
      return widget.controller.create(
        account: widget.account,
        amountCents: amountCents,
        date: date,
        categoryId: _category?.id,
        payee: _payeeController.text,
        notes: _notesController.text,
        budgetMonth: month.isEmpty ? null : month,
      );
    }

    return widget.controller.update(
      original,
      amountCents: amountCents == original.amountCents ? null : amountCents,
      date: date == _originalDate ? null : date,
      categoryId: _category?.id == original.categoryId ? null : _category?.id,
      payee: _payeeController.text,
      notes: _notesController.text,
      budgetMonth: month.isEmpty || month == _originalMonth ? null : month,
    );
  }
}
