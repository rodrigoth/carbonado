import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/deposit_status.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/dto/investment/investment_balance.dart';
import 'package:carbonado_domain/dto/investment/investment_position.dart';
import 'package:carbonado_domain/dto/investment/locked_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';

// ---------------------------------------------------------------------------
// Holding with its amount field
// ---------------------------------------------------------------------------

class HoldingRow {
  final InvestmentPosition position;
  final int? previousCents;
  final String savedText;
  final TextEditingController amountController;

  const HoldingRow({
    required this.position,
    required this.previousCents,
    required this.savedText,
    required this.amountController,
  });

  Investment get investment => position.investment;

  int? get enteredCents => Money.parseToCents(amountController.text);

  bool get isEdited =>
      amountController.text != savedText && (enteredCents == null || enteredCents != position.amountCents);

  bool get isSold => position.isSold && investment.assetClass != AssetClass.cash;
}

// ---------------------------------------------------------------------------
// Holdings of one account
// ---------------------------------------------------------------------------

class HoldingsController extends ChangeNotifier {
  HoldingsController({required this.account, required this.accountsController});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final Account account;
  final AccountsController accountsController;
  final InvestmentService _investmentService = GetIt.instance<InvestmentService>();
  final InvestmentStatusService _statusService = GetIt.instance<InvestmentStatusService>();
  final DepositLimitService _limitService = GetIt.instance<DepositLimitService>();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  late BudgetMonth _month = _investmentService.currentMonth;
  List<HoldingRow> _rows = const [];
  List<LockedMonth> _lockedMonths = const [];
  DepositStatus? _deposits;
  InvestmentBalance? _balance;
  bool _hasSold = false;
  bool _showsSold = false;
  String? _errorText;
  String? _warningText;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  BudgetMonth get month => _month;

  List<HoldingRow> get rows => _rows;

  List<LockedMonth> get lockedMonths => _lockedMonths;

  DepositStatus? get deposits => _deposits;

  InvestmentBalance? get balance => _balance;

  bool get hasSold => _hasSold;

  bool get showsSold => _showsSold;

  String? get errorText => _errorText;

  String? get warningText => _warningText;

  int get missingCount => _rows.where((row) => row.position.amountCents == null && !row.isEdited).length;

  bool get hasEdits => _rows.any((row) => row.isEdited);

  bool get hasSoldEdits =>
      _rows.any((row) => row.isEdited && row.position.isSold && row.position.amountMonth != _month);

  bool hasEditsForSale(HoldingRow sold) => _rows.any(
    (row) => row.isEdited && (row.investment == sold.investment || row.investment.assetClass == AssetClass.cash),
  );

  List<BudgetMonth> get months {
    final startKey = BudgetMonth.forDate(account.startDate).sortKey;
    final months = [_investmentService.currentMonth];
    while (months.last.sortKey > startKey) {
      months.add(months.last.previous());
    }

    return months;
  }

  bool canSell(HoldingRow row) =>
      InvestmentService.sellableTypes.contains(account.accountType) &&
      row.investment.assetClass != AssetClass.cash &&
      (row.position.amountCents ?? 0) > 0;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() => _load(keepEdits: false);

  @override
  void dispose() {
    for (final row in _rows) {
      row.amountController.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void selectMonth(BudgetMonth month) {
    _month = month;
    _load(keepEdits: false);
  }

  void toggleSold() {
    _showsSold = !_showsSold;
    _load(keepEdits: true);
  }

  void onAmountChanged() {
    _refreshBalance();
    notifyListeners();
  }

  OpResult<InvestmentBalance> save() {
    final result = _investmentService.save(accountId: account.id, month: '$_month', amounts: _inputs());
    if (result.ok) {
      accountsController.reload();
    } else {
      _errorText = result.message;
      notifyListeners();
    }

    return result;
  }

  OpResult<Investment> saveHolding({
    required Investment? holding,
    required String name,
    required String assetClass,
    required String isin,
  }) => _reloadAfter(
    holding == null
        ? _investmentService.create(accountId: account.id, name: name, assetClass: assetClass, isin: isin)
        : _investmentService.update(holding.id, name: name, assetClass: assetClass, isin: isin),
  );

  OpResult<InvestmentBalance> sell(Investment holding, {required int receivedCents, required bool sellAll}) =>
      _reloadAfter(
        _investmentService.sell(
          investmentId: holding.id,
          month: '$_month',
          receivedCents: receivedCents,
          sellAll: sellAll,
        ),
      );

  void delete(Investment holding) {
    final result = _reloadAfter(_investmentService.delete(holding.id));
    if (result.ok) return;

    _errorText = result.message;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<T> _reloadAfter<T>(OpResult<T> result) {
    if (result.ok) {
      accountsController.reload();
      _load(keepEdits: true);
      _warningText = result.warning;
      notifyListeners();
    }

    return result;
  }

  void _load({required bool keepEdits}) {
    _warningText = null;
    final previousAmounts = {
      for (final position in _positions(_month.previous(), includeSold: true))
        position.investment.id: position.amountCents,
    };
    final oldRows = {for (final row in _rows) row.investment.id: row};
    _rows = [
      for (final position in _positions(_month, includeSold: _showsSold))
        _rowOf(position, previousAmounts[position.investment.id], oldRows.remove(position.investment.id), keepEdits),
    ];
    for (final removed in oldRows.values) {
      removed.amountController.dispose();
    }
    _hasSold = _positions(_month, includeSold: true).length > _positions(_month, includeSold: false).length;
    _lockedMonths = [
      for (final locked in _statusService.lockedMonths())
        if (locked.accountName == account.name) locked,
    ];
    _deposits = _limitService.list().where((status) => status.account.id == account.id).firstOrNull;
    _refreshBalance();
    notifyListeners();
  }

  List<InvestmentPosition> _positions(BudgetMonth month, {required bool includeSold}) =>
      _investmentService.listMonth(accountId: account.id, month: '$month', includeSold: includeSold).data!;

  HoldingRow _rowOf(InvestmentPosition position, int? previousCents, HoldingRow? oldRow, bool keepEdits) {
    final amountCents = position.amountCents;
    final savedText = amountCents == null ? '' : Money.format(amountCents);
    final controller = oldRow?.amountController ?? TextEditingController();
    if (!keepEdits || oldRow == null || !oldRow.isEdited || oldRow.savedText != savedText) {
      controller.text = savedText;
    }

    return HoldingRow(
      position: position,
      previousCents: previousCents,
      savedText: savedText,
      amountController: controller,
    );
  }

  void _refreshBalance() {
    _balance = null;
    _errorText = null;
    final invalid = _rows.where((row) => _isEntered(row) && row.enteredCents == null).firstOrNull;
    if (invalid != null) {
      _errorText = InvestmentStrings.amountMissing(invalid.investment.name);
      return;
    }
    final inputs = _inputs();
    if (inputs.isEmpty) return;

    final result = _investmentService.preview(accountId: account.id, month: '$_month', amounts: inputs);
    _balance = result.data;
    _errorText = result.message;
  }

  List<InvestmentAmountInput> _inputs() => [
    for (final row in _rows)
      if (row.enteredCents case final cents? when _isEntered(row))
        InvestmentAmountInput(investmentId: row.investment.id, amountCents: cents),
  ];

  bool _isEntered(HoldingRow row) =>
      row.isEdited || row.position.amountMonth == _month || (row.position.amountCents != null && !row.position.isSold);
}
