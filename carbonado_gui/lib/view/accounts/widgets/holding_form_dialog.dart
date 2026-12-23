import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_gui/view/accounts/holdings_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/risk_pill.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class HoldingFormDialog extends StatefulWidget {
  final HoldingsController controller;
  final Investment? holding;

  const HoldingFormDialog({super.key, required this.controller, this.holding});

  @override
  State<HoldingFormDialog> createState() => _HoldingFormDialogState();
}

class _HoldingFormDialogState extends State<HoldingFormDialog> {
  late final TextEditingController _nameController = TextEditingController(text: widget.holding?.name ?? '');
  late final TextEditingController _isinController = TextEditingController(text: widget.holding?.isin ?? '');
  late AssetClass? _assetClass = widget.holding?.assetClass;

  @override
  void dispose() {
    _nameController.dispose();
    _isinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final assetClass = _assetClass;

    return FormDialog(
      title: widget.holding == null ? loc.holdings_add : loc.holdings_edit,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        FormTextField(label: loc.field_name, controller: _nameController, maxLength: Investment.nameMaxLength),
        FormDropdownField<AssetClass>(
          label: loc.field_assetClass,
          value: assetClass,
          items: AssetClass.values,
          labelOf: assetClassLabel,
          onChanged: (value) => setState(() => _assetClass = value),
        ),
        if (assetClass != null)
          Row(
            children: [
              RiskPill(assetClass),
              const SizedBox(width: ViewSettings.titleGap),
              Expanded(child: FormHelpText(InvestmentStrings.riskExplanations[assetClass.name]!)),
            ],
          ),
        FormTextField(label: loc.field_isin, controller: _isinController),
      ],
    );
  }

  OpResult<Object?> _submit() {
    final assetClass = _assetClass;
    if (assetClass == null) return invalidForm(AppLocalizations.of(context)!.holdings_classRequired);

    return widget.controller.saveHolding(
      holding: widget.holding,
      name: _nameController.text,
      assetClass: assetClass.name,
      isin: _isinController.text,
    );
  }
}
