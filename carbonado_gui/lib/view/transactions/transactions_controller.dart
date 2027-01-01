import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

// ---------------------------------------------------------------------------
// Transactions of one day
// ---------------------------------------------------------------------------

class TransactionDay {
  final int dateMs;
  final List<Transaction> transactions;

  const TransactionDay({required this.dateMs, required this.transactions});

  int get totalCents => transactions.fold(0, (sum, transaction) => sum + transaction.amountCents);
}

class TransactionsController extends ChangeNotifier {
  TransactionsController({required this.pageId, required this.pageNavController, required this.transactionsNavigator});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final TransactionsNavigator transactionsNavigator;
  final AccountService _accountService = GetIt.instance<AccountService>();
  final CategoryService _categoryService = GetIt.instance<CategoryService>();
  final TransactionService _transactionService = GetIt.instance<TransactionService>();
  final ReconciliationService _reconciliationService = GetIt.instance<ReconciliationService>();
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Account> _accounts = const [];
  List<Category> _categories = const [];
  List<Transaction> _transactions = const [];
  List<TransactionDay> _days = const [];
  AccountStats? _selectedStats;
  String? _selectedAccountId;
  bool _allAccounts = false;
  String? _categoryFilterId;
  String _query = '';
  int? _yearFilter;
  BudgetMonth? _monthFilter;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  List<Account> get accounts => _accounts;

  List<Account> get unarchivedAccounts => [
    for (final account in _accounts)
      if (!account.archived) account,
  ];

  List<Account?> get accountChoices => [
    null,
    for (final account in _accounts)
      if (!account.archived || account.id == _selectedAccountId) account,
  ];

  List<Category> categoryChoices(String? currentId) => [
    for (final category in _categories)
      if ((!category.isSystem && !category.archived) || category.id == currentId) category,
  ]..sort(Category.compareByTypeThenName);

  bool get hasTransactions => _transactions.isNotEmpty;

  Account? get selectedAccount => _accountById(_selectedAccountId);

  AccountStats? get selectedStats => _selectedStats;

  Category? get categoryFilter => categoryById(_categoryFilterId);

  List<Category?> get categoryFilterChoices => [
    null,
    ...<Category>[
      for (final category in _categories)
        if (!category.isSystem || category.id == _categoryFilterId) category,
    ]..sort(Category.compareByTypeThenName),
  ];

  int? get yearFilter => _yearFilter;

  List<int?> get yearChoices => [
    null,
    ...{?_yearFilter, for (final transaction in _transactions) transaction.budgetYear}.toList()
      ..sort((a, b) => b.compareTo(a)),
  ];

  BudgetMonth? get monthFilter => _monthFilter;

  List<BudgetMonth?> get monthChoices => [
    null,
    ...{
        ?_monthFilter,
        for (final transaction in _transactions)
          if (_yearFilter == null || transaction.budgetYear == _yearFilter) budgetMonthOf(transaction),
      }.toList()
      ..sort((a, b) => b.sortKey.compareTo(a.sortKey)),
  ];

  List<TransactionDay> get days => _days;

  Category? categoryById(String? id) {
    for (final category in _categories) {
      if (category.id == id) return category;
    }

    return null;
  }

  Account? accountById(String? id) => _accountById(id);

  BudgetMonth budgetMonthOf(Transaction transaction) =>
      BudgetMonth(year: transaction.budgetYear, month: transaction.budgetMonth);

  bool isLocked(Transaction transaction) => _transactionService.isLocked(transaction);

  bool allowsCategory(Transaction transaction) {
    final account = _accountById(transaction.accountId);
    if (account == null) return false;

    final other = _accountById(transaction.transferAccountId);

    return other == null ? account.onBudget : account.onBudget != other.onBudget;
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    _applyPendingFilter();
    reload();
    pageNavController.pageId.addListener(_onPageShow);
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    _accounts = _accountService.list()..sort(_compareAccounts);
    _categories = _categoryService.list()..sort((a, b) => _compareNames(a.name, b.name));
    if (!_allAccounts && selectedAccount == null) {
      _selectedAccountId = unarchivedAccounts.firstOrNull?.id;
    }
    final accountId = _selectedAccountId;
    final transactions = accountId == null ? _transactionService.list() : _transactionService.listByAccount(accountId);
    _transactions = transactions.reversed.toList();
    _selectedStats = _accountService.stats().where((stats) => stats.accountId == accountId).firstOrNull;
    _groupDays();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;

      _applyPendingFilter();
      reload();
    });
  }

  void _applyPendingFilter() {
    final filter = transactionsNavigator.takePending();
    if (filter == null) return;

    _setAccount(filter.accountId);
    _categoryFilterId = filter.categoryId;
    _monthFilter = filter.month;
    _yearFilter = filter.year ?? filter.month?.year;
    _query = '';
    searchController.clear();
    if (scrollController.hasClients) scrollController.jumpTo(0);
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void selectAccount(Account? account) {
    _setAccount(account?.id);
    _yearFilter = null;
    _monthFilter = null;
    reload();
  }

  void cycleAccount(int delta) {
    if (_accounts.isEmpty) return;

    final choices = accountChoices;
    final index = choices.indexOf(selectedAccount);
    selectAccount(choices[(index + delta + choices.length) % choices.length]);
  }

  void search(String query) {
    _query = query.trim().toLowerCase();
    _groupDays();
  }

  void filterYear(int? year) {
    _yearFilter = year;
    if (year != null && _monthFilter?.year != year) _monthFilter = null;
    _groupDays();
  }

  void filterMonth(BudgetMonth? month) {
    _monthFilter = month;
    if (month != null) _yearFilter = month.year;
    _groupDays();
  }

  void filterCategory(Category? category) {
    _categoryFilterId = category?.id;
    _groupDays();
  }

  OpResult<Transaction> create({
    required Account account,
    required int amountCents,
    required String date,
    required String? categoryId,
    required String payee,
    required String notes,
    required String? budgetMonth,
  }) => _reloadAfter(
    _transactionService.create(
      accountId: account.id,
      amountCents: amountCents,
      date: date,
      categoryId: categoryId,
      payee: payee,
      notes: notes,
      budgetMonth: budgetMonth,
    ),
  );

  OpResult<List<Transaction>> createTransfer({
    required Account from,
    required Account to,
    required int amountCents,
    required String date,
    required String? categoryId,
    required String payee,
    required String notes,
    required String? budgetMonth,
  }) => _reloadAfter(
    _transactionService.createTransfer(
      fromAccountId: from.id,
      toAccountId: to.id,
      amountCents: amountCents,
      date: date,
      categoryId: categoryId,
      payee: payee,
      notes: notes,
      budgetMonth: budgetMonth,
    ),
  );

  OpResult<Transaction> update(
    Transaction transaction, {
    required int? amountCents,
    required String? date,
    required String? categoryId,
    required String payee,
    required String notes,
    required String? budgetMonth,
  }) => _reloadAfter(
    _transactionService.update(
      transaction.id,
      amountCents: amountCents,
      date: date,
      categoryId: categoryId,
      payee: payee,
      notes: notes,
      budgetMonth: budgetMonth,
    ),
  );

  OpResult<void> delete(Transaction transaction) => _reloadAfter(_transactionService.delete(transaction.id));

  OpResult<Transaction> unlock(Transaction transaction) =>
      _reloadAfter(_reconciliationService.unlock(transaction.id));

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setAccount(String? accountId) {
    _selectedAccountId = accountId;
    _allAccounts = accountId == null;
  }

  Account? _accountById(String? id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }

    return null;
  }

  void _groupDays() {
    final days = <TransactionDay>[];
    for (final transaction in _transactions.where(_matches)) {
      if (days.isEmpty || days.last.dateMs != transaction.dateOccurred) {
        days.add(TransactionDay(dateMs: transaction.dateOccurred, transactions: []));
      }
      days.last.transactions.add(transaction);
    }
    _days = days;
    notifyListeners();
  }

  bool _matches(Transaction transaction) {
    final month = _monthFilter;
    if (month != null && budgetMonthOf(transaction) != month) return false;
    if (_yearFilter != null && transaction.budgetYear != _yearFilter) return false;
    if (_categoryFilterId != null && transaction.categoryId != _categoryFilterId) return false;
    if (_query.isEmpty) return true;

    final category = categoryById(transaction.categoryId)?.name ?? '';

    return [transaction.payee, transaction.notes, category].any((text) => text.toLowerCase().contains(_query));
  }

  int _compareNames(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

  int _compareAccounts(Account a, Account b) {
    if (a.onBudget != b.onBudget) return a.onBudget ? -1 : 1;

    return _compareNames(a.name, b.name);
  }

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) reload();

    return result;
  }
}
