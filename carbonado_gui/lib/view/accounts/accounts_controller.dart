import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/dto/account_performance.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_gui/dto/transactions_filter.dart';
import 'package:carbonado_gui/navigation/transactions_navigator.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

enum AccountSort { name, balance, lastUsed }

class AccountsController extends ChangeNotifier {
  AccountsController({required this.pageId, required this.pageNavController, required this.transactionsNavigator});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final TransactionsNavigator transactionsNavigator;
  final AccountService _accountService = GetIt.instance<AccountService>();
  final ReconciliationService _reconciliationService = GetIt.instance<ReconciliationService>();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Account> _accounts = const [];
  Map<String, AccountStats> _stats = const {};
  String _query = '';
  AccountSort _sort = AccountSort.name;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  AccountSort get sort => _sort;

  List<Account> ofBudget({required bool onBudget}) =>
      _accounts
          .where((account) => account.onBudget == onBudget && !account.archived && _matches(account))
          .toList()
        ..sort(_compare);

  List<Account> get archived =>
      _accounts.where((account) => account.archived && _matches(account)).toList()..sort(_compare);

  AccountStats statsOf(Account account) =>
      _stats[account.id] ?? AccountStats(accountId: account.id, balanceCents: account.initialBalanceCents);

  int totalOf({required bool onBudget}) => _accounts
      .where((account) => account.onBudget == onBudget)
      .fold(0, (sum, account) => sum + statsOf(account).balanceCents);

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

    _accounts = _accountService.list();
    _stats = {for (final stats in _accountService.stats()) stats.accountId: stats};
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void search(String query) {
    _query = query.trim().toLowerCase();
    notifyListeners();
  }

  void selectSort(AccountSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void openTransactions(Account account) => transactionsNavigator.open(TransactionsFilter(accountId: account.id));

  OpResult<AccountPerformance> performanceOf(Account account) => _accountService.performance(account.id);

  OpResult<Account> create({
    required String name,
    required String startDate,
    required bool onBudget,
    required bool showInBudget,
    required int initialBalanceCents,
    required int? closingDay,
    required IconData icon,
    required Color color,
    required String note,
  }) => _reloadAfter(
    _accountService.create(
      name: name,
      startDate: startDate,
      onBudget: onBudget,
      showInBudget: showInBudget,
      initialBalanceCents: initialBalanceCents,
      closingDay: closingDay,
      iconCode: icon.codePoint,
      colorValue: color.toARGB32(),
      note: note,
    ),
  );

  OpResult<Account> update(
    Account account, {
    required String name,
    required int initialBalanceCents,
    required int? closingDay,
    required IconData icon,
    required Color color,
    required String note,
    required bool showInBudget,
  }) {
    final updated = _accountService.update(
      account.id,
      name: name,
      initialBalanceCents: initialBalanceCents,
      iconCode: icon.codePoint,
      colorValue: color.toARGB32(),
      note: note,
      showInBudget: showInBudget,
    );
    if (!updated.ok || closingDay == account.closingDay) return _reloadAfter(updated);

    return _reloadAfter(_accountService.setClosingDay(account.id, closingDay));
  }

  OpResult<Account> archive(Account account) => _reloadAfter(_accountService.archive(account.id));

  OpResult<Account> restore(Account account) => _reloadAfter(_accountService.restore(account.id));

  OpResult<void> delete(Account account) => _reloadAfter(_accountService.delete(account.id));

  OpResult<ReconciliationResult> reconcile(
    Account account, {
    required int statementBalanceCents,
    required String statementDate,
    required bool adjust,
  }) => _reloadAfter(
    _reconciliationService.reconcile(
      accountId: account.id,
      statementBalanceCents: statementBalanceCents,
      statementDate: statementDate,
      adjust: adjust,
    ),
  );

  OpResult<ReconciliationResult> reconcileClasses(
    Account account, {
    required List<String> assetAmounts,
    required String statementDate,
    required bool adjust,
  }) => _reloadAfter(
    _reconciliationService.reconcileClasses(
      accountId: account.id,
      assetAmounts: assetAmounts,
      statementDate: statementDate,
      adjust: adjust,
    ),
  );

  OpResult<Account> setAssetClasses(Account account, List<String> assetClasses) =>
      _reloadAfter(_accountService.setAssetClasses(account.id, assetClasses));

  bool _matches(Account account) =>
      _query.isEmpty || account.name.toLowerCase().contains(_query) || account.note.toLowerCase().contains(_query);

  int _compare(Account a, Account b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final bySort = switch (_sort) {
      AccountSort.name => 0,
      AccountSort.balance => statsOf(b).balanceCents.compareTo(statsOf(a).balanceCents),
      AccountSort.lastUsed => (statsOf(b).lastUsedMs ?? 0).compareTo(statsOf(a).lastUsedMs ?? 0),
    };

    return bySort != 0 ? bySort : byName;
  }

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) reload();

    return result;
  }
}
