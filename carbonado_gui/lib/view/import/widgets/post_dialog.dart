import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';
import 'package:carbonado_gui/view/import/widgets/entry_summary.dart';

class PostDialog extends StatefulWidget {
  final ImportController controller;
  final StagedLine line;

  const PostDialog({super.key, required this.controller, required this.line});

  @override
  State<PostDialog> createState() => _PostDialogState();
}

class _PostDialogState extends State<PostDialog> {
  late final TextEditingController _notesController = TextEditingController(text: widget.line.row.notes);
  late final TextEditingController _monthController = TextEditingController(
    text: widget.controller.defaultBudgetMonth(widget.line),
  );
  late Category? _category = widget.controller.suggestedCategory(widget.line);
  late Account? _transfer = widget.controller.suggestedTransfer(widget.line);

  @override
  void dispose() {
    _notesController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FormDialog(
      title: loc.import_postTitle,
      submitLabel: loc.import_post,
      onSubmit: _submit,
      children: [
        EntrySummary(line: widget.line, accountName: widget.controller.selectedAccount?.name ?? ''),
        FormDropdownField<Account?>(
          label: loc.field_transferAccount,
          value: _transfer,
          items: [null, ...widget.controller.transferChoices],
          labelOf: (account) => account?.name ?? loc.import_noTransfer,
          onChanged: (account) => setState(() => _transfer = account),
          icon: Icons.swap_horiz,
        ),
        FormDropdownField<Category?>(
          label: loc.field_category,
          value: _category,
          items: [null, ...widget.controller.categoriesByType],
          labelOf: (category) => category?.name ?? loc.import_noCategory,
          groupOf: (category) => category == null ? null : categoryTypeLabel(loc, category.type),
          onChanged: (category) => setState(() => _category = category),
          icon: Icons.category_outlined,
        ),
        FormTextField(label: loc.field_notes, controller: _notesController),
        FormMonthField(label: loc.field_budgetMonth, controller: _monthController, hint: loc.field_budgetMonthHint),
      ],
    );
  }

  OpResult<Object?> _submit() => widget.controller.post(
    widget.line,
    category: _category,
    transfer: _transfer,
    notes: _notesController.text,
    budgetMonth: _monthController.text.trim(),
  );
}
