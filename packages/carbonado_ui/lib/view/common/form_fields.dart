import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/month_picker_dialog.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_ui/widgets/toggle_button_widget.dart';

// ---------------------------------------------------------------------------
// Date helpers
// ---------------------------------------------------------------------------

String todayDate() {
  final now = DateTime.now();
  return DayDate.format(DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch);
}

// ---------------------------------------------------------------------------
// Labelled field
// ---------------------------------------------------------------------------

class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const LabeledField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: ViewSettings.labelFontSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ViewSettings.labelGap),
        child,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Text field
// ---------------------------------------------------------------------------

InputDecoration fieldDecoration({String? hint, Widget? suffixIcon}) => InputDecoration(
  hintText: hint,
  suffixIcon: suffixIcon,
  suffixIconConstraints: const BoxConstraints(minWidth: ViewSettings.dateIconBoxWidth),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(ViewSettings.fieldRadius)),
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(
    horizontal: ViewSettings.fieldPaddingHorizontal,
    vertical: ViewSettings.fieldPaddingVertical,
  ),
);

TextInputFormatter patternFormatter(RegExp pattern) =>
    TextInputFormatter.withFunction((oldValue, newValue) => pattern.hasMatch(newValue.text) ? newValue : oldValue);

class FormTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final int? maxLength;
  final double? width;
  final RegExp? allowedPattern;
  final TextInputType? keyboardType;
  final bool obscure;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;

  const FormTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.enabled = true,
    this.onChanged,
    this.maxLength,
    this.width,
    this.allowedPattern,
    this.keyboardType,
    this.obscure = false,
    this.focusNode,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final pattern = allowedPattern;

    return LabeledField(
      label: label,
      child: SizedBox(
        width: width,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          maxLength: maxLength,
          keyboardType: keyboardType,
          obscureText: obscure,
          inputFormatters: pattern == null ? null : [patternFormatter(pattern)],
          style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
          decoration: fieldDecoration(hint: hint),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Text field with suggestions
// ---------------------------------------------------------------------------

class FormSuggestionField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? savedText;
  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  const FormSuggestionField({
    super.key,
    required this.label,
    required this.controller,
    required this.savedText,
    required this.suggestions,
    required this.onSelected,
  });

  @override
  State<FormSuggestionField> createState() => _FormSuggestionFieldState();
}

class _FormSuggestionFieldState extends State<FormSuggestionField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsBuilder: (value) => _matching(value.text),
      onSelected: widget.onSelected,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) => FormTextField(
        label: widget.label,
        controller: controller,
        focusNode: focusNode,
        onSubmitted: (_) => onFieldSubmitted(),
      ),
    );
  }

  Iterable<String> _matching(String text) {
    if (widget.suggestions.isNotEmpty && text == widget.savedText) return {text, ...widget.suggestions};

    final search = text.toLowerCase();

    return widget.suggestions.where((suggestion) => suggestion.toLowerCase().contains(search));
  }
}

// ---------------------------------------------------------------------------
// Money field
// ---------------------------------------------------------------------------

class FormMoneyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool enabled;
  final bool allowNegative;
  final ValueChanged<String>? onChanged;

  const FormMoneyField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.enabled = true,
    this.allowNegative = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormTextField(
      label: label,
      controller: controller,
      hint: hint,
      enabled: enabled,
      onChanged: onChanged,
      width: ViewSettings.valueFieldWidth,
      allowedPattern: allowNegative ? Money.inputPattern : Money.positiveInputPattern,
      keyboardType: TextInputType.numberWithOptions(decimal: true, signed: allowNegative),
    );
  }
}

// ---------------------------------------------------------------------------
// Integer field
// ---------------------------------------------------------------------------

class FormIntegerField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxDigits;
  final String? hint;
  final double width;

  const FormIntegerField({
    super.key,
    required this.label,
    required this.controller,
    required this.maxDigits,
    this.hint,
    this.width = ViewSettings.shortFieldWidth,
  });

  @override
  Widget build(BuildContext context) {
    return FormTextField(
      label: label,
      controller: controller,
      hint: hint,
      width: width,
      allowedPattern: RegExp('^\\d{0,$maxDigits}\$'),
      keyboardType: TextInputType.number,
    );
  }
}

// ---------------------------------------------------------------------------
// Field icon button
// ---------------------------------------------------------------------------

class _FieldIconButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  const _FieldIconButton({required this.icon, this.tooltip, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: ViewSettings.dateIconSize),
      tooltip: tooltip,
      padding: const EdgeInsets.symmetric(horizontal: ViewSettings.suffixButtonPadding),
      constraints: const BoxConstraints(),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      onPressed: onPressed,
    );
  }
}

// ---------------------------------------------------------------------------
// Budget month field
// ---------------------------------------------------------------------------

class FormMonthField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool clearable;

  const FormMonthField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.clearable = true,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return LabeledField(
      label: label,
      child: SizedBox(
        width: ViewSettings.valueFieldWidth,
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            readOnly: true,
            onTap: () => _pickMonth(context),
            style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
            decoration: fieldDecoration(
              hint: hint,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (clearable && value.text.isNotEmpty)
                    _FieldIconButton(
                      icon: Icons.clear,
                      tooltip: loc.field_budgetMonthClear,
                      onPressed: controller.clear,
                    ),
                  _FieldIconButton(
                    icon: Icons.calendar_month,
                    tooltip: loc.field_budgetMonthPick,
                    onPressed: () => _pickMonth(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickMonth(BuildContext context) async {
    final picked = await showDialog<BudgetMonth>(
      context: context,
      builder: (_) => MonthPickerDialog(selected: BudgetMonth.tryParse(controller.text)),
    );
    if (picked == null) return;

    controller.text = picked.toString();
  }
}

// ---------------------------------------------------------------------------
// Date field
// ---------------------------------------------------------------------------

class FormDateField extends StatelessWidget {
  static final RegExp _inputPattern = RegExp(r'^\d{0,4}(?:-\d{0,2}(?:-\d{0,2})?)?$');

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  const FormDateField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: SizedBox(
        width: ViewSettings.dateFieldWidth,
        child: TextField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          keyboardType: TextInputType.datetime,
          inputFormatters: [patternFormatter(_inputPattern)],
          style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
          decoration: fieldDecoration(
            suffixIcon: _FieldIconButton(
              icon: Icons.calendar_today,
              onPressed: enabled ? () => _pickDate(context) : null,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final firstDate = DateTime(ViewSettings.firstPickerYear);
    final lastDate = DateTime(ViewSettings.lastPickerYear);
    final picked = await showDatePicker(
      context: context,
      initialDate: _initialDate(firstDate, lastDate),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null) return;

    final text = DayDate.format(DateTime.utc(picked.year, picked.month, picked.day).millisecondsSinceEpoch);
    controller.text = text;
    onChanged?.call(text);
  }

  DateTime _initialDate(DateTime firstDate, DateTime lastDate) {
    final ms = DayDate.parseToMs(controller.text);
    if (ms == null) return DateTime.now();

    final utc = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    final date = DateTime(utc.year, utc.month, utc.day);

    return date.isBefore(firstDate) || date.isAfter(lastDate) ? DateTime.now() : date;
  }
}

// ---------------------------------------------------------------------------
// Dropdown field
// ---------------------------------------------------------------------------

class FormDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) labelOf;
  final String? Function(T item)? groupOf;
  final ValueChanged<T> onChanged;
  final IconData? icon;

  const FormDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.groupOf,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: DropdownWidget<T>(
        value: value,
        items: items,
        labelOf: labelOf,
        groupOf: groupOf,
        onChanged: onChanged,
        icon: icon,
        hintText: label,
        borderRadius: ViewSettings.fieldRadius,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Switch field
// ---------------------------------------------------------------------------

class FormToggleField extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const FormToggleField({super.key, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: ViewSettings.labelFontSize)),
        ToggleButton(
          selected: value,
          onChanged: onChanged,
          selectedLabel: loc.common_yes,
          unselectedLabel: loc.common_no,
          fontSize: ViewSettings.labelFontSize,
        ),
      ],
    );
  }
}
