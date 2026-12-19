import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/appearance_pickers.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';

class AccountFormDialog extends StatefulWidget {
  final AccountsController controller;
  final Account? account;
  final bool initialOnBudget;

  const AccountFormDialog({super.key, required this.controller, this.account, this.initialOnBudget = true});

  @override
  State<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<AccountFormDialog> {
  static final int _closingDayDigits = AccountService.closingDayMax.toString().length;

  late final TextEditingController _nameController = TextEditingController(text: widget.account?.name ?? '');
  late final TextEditingController _noteController = TextEditingController(text: widget.account?.note ?? '');
  late final TextEditingController _balanceController = TextEditingController(
    text: Money.format(widget.account?.initialBalanceCents ?? 0),
  );
  late final TextEditingController _closingDayController = TextEditingController(
    text: widget.account?.closingDay?.toString() ?? '',
  );
  final TextEditingController _startDateController = TextEditingController(text: todayDate());
  late bool _onBudget = widget.initialOnBudget;
  late bool _showInBudget = widget.account?.showInBudget ?? true;
  late IconData _icon = _initialIcon;
  late Color _color = _initialColor;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _balanceController.dispose();
    _closingDayController.dispose();
    _startDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isNew = widget.account == null;

    return FormDialog(
      title: isNew ? loc.accounts_add : loc.accounts_edit,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        FormTextField(label: loc.field_name, controller: _nameController, maxLength: Account.nameMaxLength),
        FormTextField(label: loc.field_note, controller: _noteController, maxLength: Account.noteMaxLength),
        FormMoneyField(label: loc.field_initialBalance, controller: _balanceController),
        if (isNew) ...[
          FormDateField(label: loc.field_startDate, controller: _startDateController),
          FormToggleField(
            label: loc.field_onBudget,
            value: _onBudget,
            onChanged: (value) => setState(() => _onBudget = value),
          ),
        ],
        if (!_isOnBudget)
          FormToggleField(
            label: loc.field_showInBudget,
            value: _showInBudget,
            onChanged: (value) => setState(() => _showInBudget = value),
          ),
        FormIntegerField(
          label: loc.field_closingDay,
          controller: _closingDayController,
          maxDigits: _closingDayDigits,
          hint: loc.field_closingDayHint,
        ),
        LabeledField(
          label: loc.field_icon,
          child: IconPicker(
            icons: AccountAppearance.icons,
            selected: _icon,
            color: _color,
            onChanged: (icon) => setState(() => _icon = icon),
          ),
        ),
        LabeledField(
          label: loc.field_color,
          child: ColorPicker(
            colors: AccountAppearance.colors,
            selected: _color,
            onChanged: (color) => setState(() => _color = color),
          ),
        ),
      ],
    );
  }

  IconData get _initialIcon {
    final account = widget.account;

    return account == null ? AccountAppearance.icons.first : AccountAppearance.iconOf(account.iconCode);
  }

  bool get _isOnBudget => widget.account?.onBudget ?? _onBudget;

  Color get _initialColor {
    final account = widget.account;

    return account == null ? AccountAppearance.colors.first : AccountAppearance.colorOf(account.colorValue);
  }

  OpResult<Object?> _submit() {
    final balanceText = _balanceController.text;
    final balanceCents = Money.parseToCents(balanceText);
    if (balanceCents == null) return invalidForm(MoneyStrings.invalidAmount(balanceText));

    final closingDayText = _closingDayController.text;
    final closingDay = closingDayText.isEmpty ? null : int.parse(closingDayText);

    final account = widget.account;
    if (account != null) {
      return widget.controller.update(
        account,
        name: _nameController.text,
        initialBalanceCents: balanceCents,
        closingDay: closingDay,
        icon: _icon,
        color: _color,
        note: _noteController.text,
        showInBudget: _showInBudget,
      );
    }

    return widget.controller.create(
      name: _nameController.text,
      startDate: _startDateController.text,
      onBudget: _onBudget,
      showInBudget: _showInBudget,
      initialBalanceCents: balanceCents,
      closingDay: closingDay,
      icon: _icon,
      color: _color,
      note: _noteController.text,
    );
  }
}
