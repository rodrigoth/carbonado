import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_ui/view/common/appearance_pickers.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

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
  late final TextEditingController _institutionController = TextEditingController(
    text: widget.account?.institution ?? '',
  );
  late final TextEditingController _ownerController = TextEditingController(text: widget.account?.owner ?? '');
  late final TextEditingController _openingDateController = TextEditingController(text: _initialOpeningDate);
  late final TextEditingController _priorDepositsController = TextEditingController(text: _initialPriorDeposits);
  late AccountType? _type = widget.account?.accountType;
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
    _institutionController.dispose();
    _ownerController.dispose();
    _openingDateController.dispose();
    _priorDepositsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isNew = widget.account == null;

    return FormDialog(
      width: ViewSettings.accountDialogWidth,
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
        if (!_isOnBudget) ...[
          ..._buildInvestmentFields(loc),
          FormToggleField(
            label: loc.field_showInBudget,
            value: _showInBudget,
            onChanged: (value) => setState(() => _showInBudget = value),
          ),
        ],
        if (_isOnBudget)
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

  List<Widget> _buildInvestmentFields(AppLocalizations loc) {
    final type = _type;
    final explanation = type == null ? null : accountTypeExplanation(loc, type);

    return [
      FormDropdownField<AccountType>(
        label: loc.field_accountType,
        value: type,
        items: AccountType.values,
        labelOf: accountTypeLabel,
        onChanged: (value) => setState(() => _type = value),
      ),
      if (explanation != null) FormHelpText(explanation),
      if (_hasDepositLimit) ...[
        FormDateField(label: loc.field_openingDate, controller: _openingDateController),
        FormMoneyField(
          label: loc.field_priorDeposits,
          controller: _priorDepositsController,
          hint: loc.field_priorDepositsHint,
          allowNegative: false,
        ),
      ],
      FormTextField(
        label: loc.field_institution,
        controller: _institutionController,
        hint: loc.field_institutionHint,
        maxLength: Account.detailMaxLength,
      ),
      FormTextField(label: loc.field_owner, controller: _ownerController, maxLength: Account.detailMaxLength),
    ];
  }

  bool get _hasDepositLimit => !_isOnBudget && DepositLimitService.limitedTypes.contains(_type);

  String get _initialOpeningDate {
    final openingDate = widget.account?.openingDate;

    return openingDate == null ? '' : DayDate.formatFr(openingDate);
  }

  String get _initialPriorDeposits {
    final cents = widget.account?.priorDepositsCents;

    return cents == null ? '' : Money.format(cents);
  }

  String? _changedText(TextEditingController controller, String initial) {
    final text = controller.text.trim();

    return !_hasDepositLimit || text == initial ? null : text;
  }

  String? _changedDetail(TextEditingController controller, String? initial) {
    final text = controller.text.trim();

    return text == (initial ?? '') ? null : text;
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
    final closingDay = !_isOnBudget || closingDayText.isEmpty ? null : int.parse(closingDayText);
    if (closingDay != null && (closingDay < AccountService.closingDayMin || closingDay > AccountService.closingDayMax)) {
      return invalidForm(AccountStrings.closingDayInvalid(AccountService.closingDayMin, AccountService.closingDayMax));
    }

    final openingDate = _changedText(_openingDateController, _initialOpeningDate);
    final priorText = _changedText(_priorDepositsController, _initialPriorDeposits);
    final priorDepositsCents = priorText == null ? null : Money.parseToCents(priorText);
    if (priorText != null && priorDepositsCents == null) return invalidForm(MoneyStrings.invalidAmount(priorText));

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
        accountType: _type?.name,
        institution: _changedDetail(_institutionController, account.institution),
        owner: _changedDetail(_ownerController, account.owner),
        openingDate: openingDate,
        priorDepositsCents: priorDepositsCents,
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
      accountType: _onBudget ? null : _type?.name,
      institution: _isOnBudget ? null : _institutionController.text,
      owner: _isOnBudget ? null : _ownerController.text,
      openingDate: openingDate,
      priorDepositsCents: priorDepositsCents,
    );
  }
}
