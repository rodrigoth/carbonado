import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/investment/allocation_target.dart';
import 'package:carbonado_domain/dto/investment/target_percent_input.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/risk_pill.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class TargetDialog extends StatefulWidget {
  final AccountsController controller;

  const TargetDialog({super.key, required this.controller});

  @override
  State<TargetDialog> createState() => _TargetDialogState();
}

class _TargetDialogState extends State<TargetDialog> {
  static final RegExp _percentPattern = RegExp(r'^\d{0,3}$');

  late final AllocationTarget _initial = widget.controller.target ?? widget.controller.startingTarget;
  late final List<TextEditingController> _percentControllers = [
    for (final assetClass in AssetClass.values) TextEditingController(text: _initial.percentOf(assetClass).toString()),
  ];

  @override
  void dispose() {
    for (final controller in _percentControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final total = AssetClass.values.fold(0, (sum, assetClass) => sum + _percentOf(assetClass));

    return FormDialog(
      title: widget.controller.target == null ? loc.allocation_setTarget : loc.allocation_editTarget,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        FormHelpText(loc.allocation_targetHelp),
        for (final assetClass in AssetClass.values) _buildLevel(assetClass),
        Text(
          loc.allocation_targetTotal(total),
          textAlign: TextAlign.end,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: total == AllocationTarget.percentTotal ? StatusColors.positive : StatusColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildLevel(AssetClass assetClass) {
    final controller = _percentControllers[assetClass.index];

    return Row(
      spacing: ViewSettings.titleGap,
      children: [
        Expanded(child: Text(assetClassLabel(assetClass))),
        RiskPill(assetClass),
        SizedBox(
          width: ViewSettings.allocationPercentWidth,
          child: TextField(
            controller: controller,
            onTap: () => controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length),
            onChanged: (_) => setState(() {}),
            textAlign: TextAlign.end,
            keyboardType: TextInputType.number,
            inputFormatters: [patternFormatter(_percentPattern)],
            style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
            decoration: fieldDecoration(),
          ),
        ),
        const Text('%'),
      ],
    );
  }

  int _percentOf(AssetClass assetClass) => int.tryParse(_percentControllers[assetClass.index].text) ?? 0;

  OpResult<Object?> _submit() => widget.controller.saveTarget([
    for (final assetClass in AssetClass.values)
      TargetPercentInput(assetClass: assetClass.name, percent: _percentOf(assetClass)),
  ]);
}
