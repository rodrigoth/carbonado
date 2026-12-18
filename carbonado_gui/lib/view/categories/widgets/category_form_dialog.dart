import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/categories/categories_controller.dart';
import 'package:carbonado_ui/view/common/appearance_pickers.dart';
import 'package:carbonado_ui/view/common/category_appearance.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';

class CategoryFormDialog extends StatefulWidget {
  final CategoriesController controller;
  final Category? category;
  final CategoryType initialType;

  const CategoryFormDialog({
    super.key,
    required this.controller,
    this.category,
    this.initialType = CategoryType.expense,
  });

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late final TextEditingController _nameController = TextEditingController(text: widget.category?.name ?? '');
  late final TextEditingController _noteController = TextEditingController(text: widget.category?.note ?? '');
  late CategoryType _type = widget.initialType;
  late bool _isRecurrent = widget.category?.isRecurrent ?? false;
  late IconData _icon = _initialIcon;
  late Color _color = _initialColor;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isNew = widget.category == null;

    return FormDialog(
      title: isNew ? loc.categories_add : loc.categories_edit,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        FormTextField(label: loc.field_name, controller: _nameController, maxLength: Category.nameMaxLength),
        if (isNew)
          FormDropdownField<CategoryType>(
            label: loc.field_type,
            value: _type,
            items: CategoryType.values,
            labelOf: (type) => categoryTypeLabel(loc, type),
            onChanged: (type) => setState(() => _type = type),
            icon: Icons.category_outlined,
          ),
        FormTextField(label: loc.field_note, controller: _noteController, maxLength: Category.noteMaxLength),
        LabeledField(
          label: loc.field_icon,
          child: IconPicker(
            icons: CategoryAppearance.icons,
            selected: _icon,
            color: _color,
            onChanged: (icon) => setState(() => _icon = icon),
          ),
        ),
        LabeledField(
          label: loc.field_color,
          child: ColorPicker(
            colors: CategoryAppearance.colors,
            selected: _color,
            onChanged: (color) => setState(() => _color = color),
          ),
        ),
        FormToggleField(
          label: loc.field_recurrent,
          value: _isRecurrent,
          onChanged: (value) => setState(() => _isRecurrent = value),
        ),
      ],
    );
  }

  IconData get _initialIcon {
    final category = widget.category;

    return category == null ? CategoryAppearance.icons.first : CategoryAppearance.iconOf(category.iconCode);
  }

  Color get _initialColor {
    final category = widget.category;

    return category == null ? CategoryAppearance.colors.first : CategoryAppearance.colorOf(category.colorValue);
  }

  OpResult<Object?> _submit() {
    final category = widget.category;
    if (category != null) {
      return widget.controller.update(
        category,
        name: _nameController.text,
        isRecurrent: _isRecurrent,
        icon: _icon,
        color: _color,
        note: _noteController.text,
      );
    }

    return widget.controller.create(
      name: _nameController.text,
      type: _type,
      isRecurrent: _isRecurrent,
      icon: _icon,
      color: _color,
      note: _noteController.text,
    );
  }
}
