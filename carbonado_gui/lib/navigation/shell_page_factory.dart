import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/navigation/app_page.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_gui/view/accounts/accounts_view.dart';
import 'package:carbonado_gui/view/ai_chat/ai_chat_view.dart';
import 'package:carbonado_gui/view/budget/budget_view.dart';
import 'package:carbonado_gui/view/categories/categories_view.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_view.dart';
import 'package:carbonado_gui/view/history/history_view.dart';
import 'package:carbonado_gui/view/import/import_view.dart';
import 'package:carbonado_gui/view/settings/settings_view.dart';
import 'package:carbonado_gui/view/sync/sync_view.dart';
import 'package:carbonado_gui/view/transactions/transactions_view.dart';
import 'package:carbonado_gui/view/whats_new/whats_new_view.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

// ---------------------------------------------------------------------------
// Shell page factory
// ---------------------------------------------------------------------------

class ShellPageFactory {
  static const String dashboardPageId = 'dashboard';
  static const String budgetPageId = 'budget';
  static const String transactionsPageId = 'transactions';
  static const String aiChatPageId = 'ai-chat';
  static const String importPageId = 'import';
  static const String accountsPageId = 'accounts';
  static const String categoriesPageId = 'categories';
  static const String historyPageId = 'history';
  static const String syncPageId = 'sync';
  static const String settingsPageId = 'settings';
  static const String whatsNewPageId = 'whats-new';

  final PageNavController navController;

  final bool isDemo;

  final TransactionsNavigator transactionsNavigator;

  ShellPageFactory({required this.navController, required this.isDemo})
    : transactionsNavigator = TransactionsNavigator(pageNavigator: navController, pageId: transactionsPageId);

  List<AppPage> build(AppLocalizations loc) {
    return [
      AppPage(
        id: dashboardPageId,
        label: loc.nav_dashboard,
        icon: PageIcons.dashboard,
        order: 5,
        category: loc.nav_groupBudget,
        builder: (_) => DashboardView(
          pageId: dashboardPageId,
          pageNavController: navController,
          transactionsNavigator: transactionsNavigator,
        ),
      ),
      AppPage(
        id: budgetPageId,
        label: loc.nav_budget,
        icon: PageIcons.budget,
        order: 10,
        category: loc.nav_groupBudget,
        builder: (_) => BudgetView(
          pageId: budgetPageId,
          pageNavController: navController,
          transactionsNavigator: transactionsNavigator,
        ),
      ),
      AppPage(
        id: transactionsPageId,
        label: loc.nav_transactions,
        icon: PageIcons.transactions,
        order: 20,
        category: loc.nav_groupBudget,
        builder: (_) => TransactionsView(
          pageId: transactionsPageId,
          pageNavController: navController,
          transactionsNavigator: transactionsNavigator,
        ),
      ),
      if (!isDemo)
        AppPage(
          id: aiChatPageId,
          label: loc.nav_aiChat,
          icon: PageIcons.aiChat,
          order: 25,
          category: loc.nav_groupBudget,
          builder: (_) => AiChatView(pageId: aiChatPageId, pageNavController: navController),
        ),
      AppPage(
        id: importPageId,
        label: loc.nav_import,
        icon: PageIcons.csvImport,
        order: 45,
        category: loc.nav_groupData,
        builder: (_) => ImportView(pageId: importPageId, pageNavController: navController),
      ),
      AppPage(
        id: accountsPageId,
        label: loc.nav_accounts,
        icon: PageIcons.accounts,
        order: 30,
        category: loc.nav_groupManage,
        builder: (_) => AccountsView(
          pageId: accountsPageId,
          pageNavController: navController,
          transactionsNavigator: transactionsNavigator,
        ),
      ),
      AppPage(
        id: categoriesPageId,
        label: loc.nav_categories,
        icon: PageIcons.categories,
        order: 40,
        category: loc.nav_groupManage,
        builder: (_) => CategoriesView(pageId: categoriesPageId, pageNavController: navController),
      ),
      AppPage(
        id: historyPageId,
        label: loc.nav_history,
        icon: PageIcons.history,
        order: 60,
        category: loc.nav_groupData,
        builder: (_) => HistoryView(pageId: historyPageId, pageNavController: navController),
      ),
      if (!isDemo)
        AppPage(
          id: syncPageId,
          label: loc.nav_sync,
          icon: PageIcons.sync,
          order: 50,
          category: loc.nav_groupData,
          builder: (_) => SyncView(pageId: syncPageId, pageNavController: navController),
        ),
      AppPage(
        id: settingsPageId,
        label: loc.nav_settings,
        icon: PageIcons.settings,
        order: 70,
        category: loc.nav_groupApp,
        builder: (_) => const SettingsView(),
      ),
      AppPage(
        id: whatsNewPageId,
        label: loc.nav_whatsNew,
        icon: PageIcons.whatsNew,
        order: 80,
        category: loc.nav_groupApp,
        builder: (_) => const WhatsNewView(),
      ),
    ];
  }
}
