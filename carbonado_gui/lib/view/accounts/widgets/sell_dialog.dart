import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/view/accounts/holdings_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';

class SellDialog extends StatefulWidget {
  final HoldingsController controller;
  final HoldingRow row;

  const SellDialog({super.key, required this.controller, required this.row});

  @override
  State<SellDialog> createState() => _SellDialogState();
}

class _SellDialogState extends State<SellDialog> {
  late final TextEditingController _amountController = TextEditingController(text: widget.row.savedText);
  bool _sellAll = true;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FormDialog(
      title: loc.holdings_sellTitle(widget.row.investment.name),
      submitLabel: loc.holdings_sell,
      onSubmit: _submit,
      children: [
        FormHelpText(loc.holdings_sellHelp(monthLabel(widget.controller.month))),
        FormToggleField(
          label: loc.holdings_sellAll,
          value: _sellAll,
          onChanged: (value) => setState(() => _sellAll = value),
        ),
        FormMoneyField(label: loc.field_amountReceived, controller: _amountController, allowNegative: false),
      ],
    );
  }

  OpResult<Object?> _submit() {
    final amountText = _amountController.text;
    final receivedCents = Money.parseToCents(amountText);
    if (receivedCents == null) return invalidForm(MoneyStrings.invalidAmount(amountText));

    return widget.controller.sell(widget.row.investment, receivedCents: receivedCents, sellAll: _sellAll);
  }
}
