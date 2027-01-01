import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/dto/asset_allocation.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment_gains.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/dto/year_overview.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_gui/dto/month_rate.dart';
import 'package:carbonado_gui/dto/month_trend.dart';
import 'package:carbonado_gui/dto/transactions_filter.dart';
import 'package:carbonado_gui/dto/unreconciled_account.dart';
import 'package:carbonado_gui/navigation/shell_page_factory.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required this.pageId,
    required this.pageNavController,
    required this.transactionsNavigator,
  });

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final TransactionsNavigator transactionsNavigator;
  final AccountService _accountService = GetIt.instance<AccountService>();
  final BudgetService _budgetService = GetIt.instance<BudgetService>();
  final CategoryService _categoryService = GetIt.instance<CategoryService>();
  final ImportService _importService = GetIt.instance<ImportService>();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  int _year = DateTime.now().year;
  List<int> _years = const [];
  YearOverview? _overview;
  NetWorth _netWorth = const NetWorth(onBudgetCents: 0, offBudgetCents: 0);
  List<MonthNetWorth> _monthEndNetWorth = const [];
  InvestmentGains _investmentGains = const InvestmentGains(accounts: []);
  AssetAllocation _assetAllocation = const AssetAllocation(lines: []);
  Map<String, Category> _categories = const {};
  List<UnreconciledAccount> _unreconciled = const [];
  int _stagedCount = 0;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  int get year => _year;

  List<int> get years => _years;

  YearOverview? get overview => _overview;

  NetWorth get netWorth => _netWorth;

  InvestmentGains get investmentGains => _investmentGains;

  AssetAllocation get assetAllocation => _assetAllocation;

  List<UnreconciledAccount> get unreconciled => _unreconciled;

  int get stagedCount => _stagedCount;

  int get attentionCount => _unreconciled.length + (_stagedCount > 0 ? 1 : 0);

  Category? categoryOf(YearCategoryLine line) => _categories[line.categoryId];

  int get lastRealMonth {
    final now = DateTime.now();
    if (_year < now.year) return BudgetMonth.monthsInYear;
    if (_year > now.year) return 0;

    return now.month;
  }

  List<MonthTrend> get trend {
    final overview = _overview;
    if (overview == null) return const [];

    return [
      for (var month = 1; month <= BudgetMonth.monthsInYear; month++)
        _trendOf(overview, month, isPlanned: month > lastRealMonth),
    ];
  }

  double? get savingsRate {
    final overview = _overview;
    if (overview == null) return null;

    final months = [for (var month = 1; month <= lastRealMonth; month++) month];

    return _rateOf(
      months.fold(
        0,
        (sum, month) =>
            sum + overview.monthTotals(CategoryType.income, month).realCents,
      ),
      months.fold(
        0,
        (sum, month) =>
            sum + overview.monthTotals(CategoryType.saving, month).realCents,
      ),
    );
  }

  List<MonthRate> get monthlySavingsRates {
    final overview = _overview;
    if (overview == null) return const [];

    return [
      for (var month = 1; month <= lastRealMonth; month++)
        if (_rateOf(
              overview.monthTotals(CategoryType.income, month).realCents,
              overview.monthTotals(CategoryType.saving, month).realCents,
            )
            case final rate?)
          MonthRate(month: month, rate: rate),
    ];
  }

  List<MonthNetWorth> get netWorthTrend =>
      _monthEndNetWorth.take(lastRealMonth).toList();

  List<YearCategoryLine> get topExpenses {
    final lines =
        _overview
            ?.linesOf(CategoryType.expense)
            .where((line) => line.realCents > 0)
            .toList() ??
        [];
    lines.sort((a, b) => b.realCents.compareTo(a.realCents));

    return lines.take(ViewSettings.topExpenseCategoryCount).toList();
  }

  List<YearCategoryLine> get overBudget {
    final lines =
        _overview
            ?.linesOf(CategoryType.expense)
            .where((line) => line.remainingCents < 0)
            .toList() ??
        [];

    return lines..sort((a, b) => a.remainingCents.compareTo(b.remainingCents));
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    reload();
    pageNavController.pageId.addListener(_onPageShow);
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    scrollController.dispose();
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    _years = _budgetService.years();
    _overview = _budgetService.year('$_year').data;
    _netWorth = _accountService.netWorth();
    _monthEndNetWorth =
        _accountService.monthEndNetWorth('$_year').data ?? const [];
    _investmentGains = _accountService.investmentGains('$_year').data ?? const InvestmentGains(accounts: []);
    _assetAllocation = _accountService.assetAllocation();
    _categories = {
      for (final category in _categoryService.listUserCategories())
        category.id: category,
    };
    _unreconciled = _unreconciledAccounts();
    _stagedCount = _importService.stagedCount();
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void selectYear(int year) {
    _year = year;
    reload();
  }

  void openCategory(YearCategoryLine line) => transactionsNavigator.open(
    TransactionsFilter(categoryId: line.categoryId, year: _year),
  );

  void openAccounts() =>
      pageNavController.goTo(ShellPageFactory.accountsPageId);

  void openImport() => pageNavController.goTo(ShellPageFactory.importPageId);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<UnreconciledAccount> _unreconciledAccounts() {
    final accounts = {
      for (final account in _accountService.listUnarchived()) account.id: account,
    };

    return [
      for (final stats in _accountService.stats())
        if (stats.unreconciledCount > 0)
          if (accounts[stats.accountId] case final account?)
            UnreconciledAccount(
              account: account,
              count: stats.unreconciledCount,
            ),
    ];
  }

  MonthTrend _trendOf(
    YearOverview overview,
    int month, {
    required bool isPlanned,
  }) {
    int amountOf(CategoryType type) {
      final totals = overview.monthTotals(type, month);
      return isPlanned ? totals.plannedCents : totals.realCents;
    }

    return MonthTrend(
      month: month,
      incomeCents: amountOf(CategoryType.income),
      expenseCents: amountOf(CategoryType.expense),
      debtCents: amountOf(CategoryType.debt),
      savingCents: amountOf(CategoryType.saving),
      isPlanned: isPlanned,
    );
  }

  double? _rateOf(int incomeCents, int savingCents) =>
      incomeCents > 0 ? savingCents / incomeCents : null;
}
