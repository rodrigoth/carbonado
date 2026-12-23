import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/transactions/transactions_controller.dart';
import 'package:carbonado_gui/view/transactions/widgets/transaction_form_dialog.dart';
import 'package:carbonado_gui/view/transactions/widgets/transfer_form_dialog.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_ui/widgets/icon_button_widget.dart';

class TransactionsHeaderBar extends StatelessWidget {
  static const int _minAccountsForTransfer = 2;

  const TransactionsHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TransactionsController>();
    final loc = AppLocalizations.of(context)!;
    final account = controller.selectedAccount;

    return PageHeaderBar(
      icon: PageIcons.transactions,
      title: loc.nav_transactions,
      actions: (compact) => [
        if (!compact) ...[
          SizedBox(
            width: ViewSettings.transactionSelectorWidth,
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.search,
              style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
              decoration: fieldDecoration(
                hint: loc.transactions_search,
                suffixIcon: const Icon(Icons.search, size: ViewSettings.dateIconSize),
              ),
            ),
          ),
          SizedBox(
            width: ViewSettings.yearFilterWidth,
            child: DropdownWidget<int?>(
              value: controller.yearFilter,
              items: controller.yearChoices,
              labelOf: (year) => year?.toString() ?? loc.transactions_allYears,
              onChanged: controller.filterYear,
              icon: Icons.event_outlined,
              hintText: loc.transactions_allYears,
            ),
          ),
          SizedBox(
            width: ViewSettings.monthFilterWidth,
            child: DropdownWidget<BudgetMonth?>(
              value: controller.monthFilter,
              items: controller.monthChoices,
              labelOf: (month) => _monthLabel(loc, month),
              onChanged: controller.filterMonth,
              icon: Icons.calendar_month_outlined,
              hintText: loc.transactions_allMonths,
            ),
          ),
        ],
        SizedBox(
          width: ViewSettings.transactionSelectorWidth,
          child: DropdownWidget<Category?>(
            value: controller.categoryFilter,
            items: controller.categoryFilterChoices,
            labelOf: (category) => category?.name ?? loc.transactions_allCategories,
            groupOf: (category) => category == null ? null : categoryTypeLabel(loc, category.type),
            onChanged: controller.filterCategory,
            icon: Icons.category_outlined,
            hintText: loc.transactions_allCategories,
          ),
        ),
        if (!compact)
          IconButtonWidget(
            icon: Icons.arrow_back,
            buttonWidth: ViewSettings.iconButtonWidth,
            onPressed: () => controller.cycleAccount(-1),
          ),
        SizedBox(
          width: ViewSettings.transactionSelectorWidth,
          child: DropdownWidget<Account?>(
            value: account,
            items: controller.accountChoices,
            labelOf: (item) => item?.name ?? loc.transactions_allAccounts,
            groupOf: (item) => switch (item?.onBudget) {
              null => null,
              true => loc.accounts_onBudgetSection,
              false => loc.accounts_offBudgetSection,
            },
            onChanged: controller.selectAccount,
            icon: Icons.account_balance_outlined,
            hintText: loc.transactions_allAccounts,
          ),
        ),
        if (!compact)
          IconButtonWidget(
            icon: Icons.arrow_forward,
            buttonWidth: ViewSettings.iconButtonWidth,
            onPressed: () => controller.cycleAccount(1),
          ),
        if (account == null || account.onBudget)
          IconButtonWidget(
            icon: Icons.add,
            tooltip: loc.transactions_add,
            buttonWidth: ViewSettings.iconButtonWidth,
            onPressed: account == null
                ? null
                : () => showFormDialog(
                    context,
                    dialog: TransactionFormDialog(controller: controller, account: account),
                    successMessage: loc.transactions_created,
                  ),
          ),
        IconButtonWidget(
          icon: Icons.swap_horiz,
          tooltip: loc.transactions_addTransfer,
          buttonWidth: ViewSettings.iconButtonWidth,
          onPressed: account == null || controller.accounts.length < _minAccountsForTransfer
              ? null
              : () => showFormDialog(
                  context,
                  dialog: TransferFormDialog(controller: controller, account: account),
                  successMessage: loc.transactions_transferCreated,
                ),
        ),
      ],
    );
  }

  String _monthLabel(AppLocalizations loc, BudgetMonth? month) =>
      month == null ? loc.transactions_allMonths : DateFormat.yMMMM().format(DateTime(month.year, month.month));
}
