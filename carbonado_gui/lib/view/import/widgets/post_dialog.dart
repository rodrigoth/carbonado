import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';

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
  Category? _category;
  Account? _transfer;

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
        _EntrySummary(line: widget.line, accountName: widget.controller.selectedAccount?.name ?? ''),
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

// ---------------------------------------------------------------------------
// Staged entry summary
// ---------------------------------------------------------------------------

class _EntrySummary extends StatelessWidget {
  final StagedLine line;
  final String accountName;

  const _EntrySummary({required this.line, required this.accountName});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final row = line.row;
    final match = line.match;
    final mutedStyle = TextStyle(fontSize: ViewSettings.tableHeaderFontSize, color: cs.onSurfaceVariant);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ViewSettings.summaryTilePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TableText(
                    row.payee,
                    style: const TextStyle(fontSize: ViewSettings.fieldFontSize, fontWeight: FontWeight.w600),
                  ),
                ),
                MoneyText(row.amountCents, bold: true, colorPositive: true),
              ],
            ),
            const SizedBox(height: ViewSettings.labelGap),
            Text('${DayDate.format(row.dateMs)} · $accountName', style: mutedStyle),
            if (row.notes.isNotEmpty) Text(row.notes, style: mutedStyle),
            if (match != null) ...[
              const SizedBox(height: ViewSettings.labelGap),
              Row(
                children: [
                  StatusPill(loc.import_possibleDuplicate, warning: true),
                  const SizedBox(width: ViewSettings.labelGap),
                  Expanded(
                    child: TableText(
                      loc.import_duplicateOf(DayDate.format(match.dateOccurred), match.payee),
                      style: mutedStyle,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
