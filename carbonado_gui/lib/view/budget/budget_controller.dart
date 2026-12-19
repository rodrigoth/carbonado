import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/dto/transactions_filter.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class BudgetController extends ChangeNotifier {
  BudgetController({required this.pageId, required this.pageNavController, required this.transactionsNavigator});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final TransactionsNavigator transactionsNavigator;
  final BudgetService _budgetService = GetIt.instance<BudgetService>();
  final PlanService _planService = GetIt.instance<PlanService>();
  final CategoryService _categoryService = GetIt.instance<CategoryService>();
  final AccountService _accountService = GetIt.instance<AccountService>();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  BudgetMonth _month = _currentMonth();
  MonthSummary? _summary;
  Map<String, Category> _categories = const {};
  Map<String, Account> _accounts = const {};
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  BudgetMonth get month => _month;

  MonthSummary? get summary => _summary;

  List<CategoryLine> linesOf(CategoryType type) =>
      _summary?.lines.where((line) => line.type == type).toList() ?? const [];

  Category? categoryOf(CategoryLine line) => _categories[line.categoryId];

  Account? accountOf(CategoryLine line) => line.isAccount ? _accounts[line.categoryId] : null;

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

    _summary = _budgetService.month(_month.toString()).data;
    _categories = {for (final category in _categoryService.listUserCategories()) category.id: category};
    _accounts = {for (final account in _accountService.list()) account.id: account};
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void showPreviousMonth() {
    _month = _month.previous();
    reload();
  }

  void showNextMonth() {
    _month = _month.next();
    reload();
  }

  void openTransactions(CategoryLine line) => transactionsNavigator.open(
    line.isAccount
        ? TransactionsFilter(accountId: line.categoryId, month: _month)
        : TransactionsFilter(categoryId: line.categoryId, month: _month),
  );

  OpResult<Object?> setPlanned(CategoryLine line, String amount) {
    final amountCents = Money.parseToCents(amount);
    if (amountCents == null) {
      return OpResult.fail(code: OpErrorCode.invalidValue, message: MoneyStrings.invalidAmount(amount));
    }
    if (amountCents == line.plannedCents) return const OpResult.ok();

    return _reloadAfter(
      _planService.setPlanned(categoryId: line.categoryId, month: _month.toString(), amountCents: amountCents),
    );
  }

  OpResult<List<CategoryPeriod>> copyPreviousPlans() =>
      _reloadAfter(_planService.copyRecurrent(from: _month.previous().toString(), to: _month.toString()));

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static BudgetMonth _currentMonth() {
    final now = DateTime.now();

    return BudgetMonth(year: now.year, month: now.month);
  }

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) reload();

    return result;
  }
}
