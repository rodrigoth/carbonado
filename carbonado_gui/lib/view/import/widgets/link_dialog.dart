import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/import/import_controller.dart';
import 'package:carbonado_gui/view/import/widgets/entry_summary.dart';

class LinkDialog extends StatefulWidget {
  final ImportController controller;
  final StagedLine line;

  const LinkDialog({super.key, required this.controller, required this.line});

  @override
  State<LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<LinkDialog> {
  late final List<Transaction> _candidates = widget.controller.linkCandidates(widget.line);
  late Transaction? _selected = widget.line.match == null ? null : _candidates.first;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FormDialog(
      title: loc.import_linkTitle,
      submitLabel: loc.import_link,
      onSubmit: () => _submit(loc),
      children: [
        EntrySummary(line: widget.line, accountName: widget.controller.selectedAccount?.name ?? ''),
        FormDropdownField<Transaction>(
          label: loc.import_linkTransaction,
          value: _selected,
          items: _candidates,
          labelOf: (transaction) => loc.import_linkOption(
            DayDate.formatFr(transaction.dateOccurred),
            widget.controller.linkTitle(transaction),
            Money.formatCurrency(transaction.amountCents),
          ),
          onChanged: (transaction) => setState(() => _selected = transaction),
          icon: Icons.link,
        ),
        Text(
          loc.import_linkHint,
          style: TextStyle(
            fontSize: ViewSettings.tableHeaderFontSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  OpResult<Object?> _submit(AppLocalizations loc) {
    final selected = _selected;
    if (selected == null) return invalidForm(loc.import_linkChoose);

    return widget.controller.link(widget.line, selected);
  }
}
