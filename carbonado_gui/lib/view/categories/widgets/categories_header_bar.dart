import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/categories/categories_controller.dart';
import 'package:carbonado_gui/view/categories/widgets/category_form_dialog.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class CategoriesHeaderBar extends StatelessWidget {
  const CategoriesHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CategoriesController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.categories,
      title: loc.nav_categories,
      actions: (compact) => [
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: TextField(
            onChanged: controller.search,
            style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
            decoration: fieldDecoration(
              hint: loc.categories_search,
              suffixIcon: const Icon(Icons.search, size: ViewSettings.dateIconSize),
            ),
          ),
        ),
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<CategorySort>(
            value: controller.sort,
            items: CategorySort.values,
            labelOf: (sort) => _sortLabel(loc, sort),
            onChanged: controller.selectSort,
            icon: Icons.sort,
          ),
        ),
        HeaderButton(
          compact: compact,
          icon: Icons.add,
          label: loc.categories_add,
          onPressed: () => showFormDialog(
            context,
            dialog: CategoryFormDialog(controller: controller),
            successMessage: loc.categories_created,
          ),
        ),
      ],
    );
  }

  String _sortLabel(AppLocalizations loc, CategorySort sort) => switch (sort) {
    CategorySort.name => loc.categories_sortName,
    CategorySort.monthlyAverage => loc.categories_sortAverage,
    CategorySort.lastUsed => loc.categories_sortLastUsed,
  };
}
