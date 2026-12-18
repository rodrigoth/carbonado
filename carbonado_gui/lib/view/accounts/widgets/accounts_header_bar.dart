import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_gui/view/accounts/widgets/account_form_dialog.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';

class AccountsHeaderBar extends StatelessWidget {
  const AccountsHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountsController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.accounts,
      title: loc.nav_accounts,
      actions: (compact) => [
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: TextField(
            onChanged: controller.search,
            style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
            decoration: fieldDecoration(
              hint: loc.accounts_search,
              suffixIcon: const Icon(Icons.search, size: ViewSettings.dateIconSize),
            ),
          ),
        ),
        SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<AccountSort>(
            value: controller.sort,
            items: AccountSort.values,
            labelOf: (sort) => _sortLabel(loc, sort),
            onChanged: controller.selectSort,
            icon: Icons.sort,
          ),
        ),
        HeaderButton(
          compact: compact,
          icon: Icons.add,
          label: loc.accounts_add,
          onPressed: () => showFormDialog(
            context,
            dialog: AccountFormDialog(controller: controller),
            successMessage: loc.accounts_created,
          ),
        ),
      ],
    );
  }

  String _sortLabel(AppLocalizations loc, AccountSort sort) => switch (sort) {
    AccountSort.name => loc.accounts_sortName,
    AccountSort.balance => loc.accounts_sortBalance,
    AccountSort.lastUsed => loc.accounts_sortLastUsed,
  };
}
