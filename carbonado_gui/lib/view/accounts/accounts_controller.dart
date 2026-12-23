import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/allocation_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/allocation.dart';
import 'package:carbonado_domain/dto/investment/allocation_target.dart';
import 'package:carbonado_domain/dto/investment/asset_class_amount.dart';
import 'package:carbonado_domain/dto/investment/monthly_reminder.dart';
import 'package:carbonado_domain/dto/investment/safety_cushion.dart';
import 'package:carbonado_domain/dto/investment/target_percent_input.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_gui/dto/holdings_summary.dart';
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
  final InvestmentService _investmentService = GetIt.instance<InvestmentService>();
  final AllocationService _allocationService = GetIt.instance<AllocationService>();
  final InvestmentStatusService _statusService = GetIt.instance<InvestmentStatusService>();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Account> _accounts = const [];
  Map<String, AccountStats> _stats = const {};
  Map<String, HoldingsSummary> _holdings = const {};
  late Allocation _allocation;
  late MonthlyReminder _reminder;
  AllocationTarget? _target;
  SafetyCushion? _cushion;
  int _investCents = 0;
  List<AssetClassAmount> _split = const [];
  String _query = '';
  AccountSort _sort = AccountSort.name;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  AccountSort get sort => _sort;

  List<Account> ofBudget({required bool onBudget}) =>
      _accounts.where((account) => account.onBudget == onBudget && _matches(account)).toList()..sort(_compare);

  AccountStats statsOf(Account account) =>
      _stats[account.id] ?? AccountStats(accountId: account.id, balanceCents: account.initialBalanceCents);

  HoldingsSummary holdingsOf(Account account) => _holdings[account.id] ?? const HoldingsSummary(count: 0);

  Allocation get allocation => _allocation;

  AllocationTarget? get target => _target;

  AllocationTarget get startingTarget => _allocationService.startingTarget();

  MonthlyReminder get reminder => _reminder;

  SafetyCushion? get cushion => _cushion;

  List<AssetClassAmount> get split => _split;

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
    _holdings = {
      for (final account in _accounts)
        if (!account.onBudget) account.id: _summaryOf(account),
    };
    _allocation = _allocationService.current();
    _target = _allocationService.target();
    _reminder = _statusService.monthlyReminder();
    _cushion = _statusService.safetyCushion();
    _refreshSplit();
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

  void setInvestAmount(int amountCents) {
    _investCents = amountCents;
    _refreshSplit();
    notifyListeners();
  }

  OpResult<AllocationTarget> saveTarget(List<TargetPercentInput> percents) =>
      _reloadAfter(_allocationService.setTarget(percents));

  void openTransactions(Account account) => transactionsNavigator.open(TransactionsFilter(accountId: account.id));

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
    required String? accountType,
    required String? institution,
    required String? owner,
    required String? openingDate,
    required int? priorDepositsCents,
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
      accountType: accountType,
      institution: institution,
      owner: owner,
      openingDate: openingDate,
      priorDepositsCents: priorDepositsCents,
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
    required String? accountType,
    required String? institution,
    required String? owner,
    required String? openingDate,
    required int? priorDepositsCents,
  }) {
    final updated = _accountService.update(
      account.id,
      name: name,
      initialBalanceCents: initialBalanceCents,
      iconCode: icon.codePoint,
      colorValue: color.toARGB32(),
      note: note,
      showInBudget: showInBudget,
      accountType: accountType,
      institution: institution,
      owner: owner,
      openingDate: openingDate,
      priorDepositsCents: priorDepositsCents,
    );
    if (!updated.ok || closingDay == account.closingDay) return _reloadAfter(updated);

    return _reloadAfter(_accountService.setClosingDay(account.id, closingDay));
  }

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

  void _refreshSplit() =>
      _split = _investCents == 0 || _target == null ? const [] : _allocationService.split(_investCents).data!;

  HoldingsSummary _summaryOf(Account account) {
    final month = _investmentService.currentMonth;
    final positions = _investmentService.listMonth(accountId: account.id, month: '$month').data!;
    BudgetMonth? lastMonth;
    for (final position in positions) {
      final entered = position.amountMonth;
      if (entered != null && (lastMonth == null || entered.sortKey > lastMonth.sortKey)) lastMonth = entered;
    }

    return HoldingsSummary(count: positions.where((position) => !position.isSold).length, lastMonth: lastMonth);
  }

  bool _matches(Account account) =>
      _query.isEmpty ||
      [
        account.name,
        account.note,
        ?account.institution,
        ?account.owner,
      ].any((text) => text.toLowerCase().contains(_query));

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
