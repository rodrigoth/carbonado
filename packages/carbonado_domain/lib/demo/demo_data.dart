import 'dart:math';

import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/demo_text.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Demo categories
// ---------------------------------------------------------------------------

class _DemoCategory {
  final DemoText name;
  final CategoryType type;
  final int iconCode;
  final int colorValue;
  final bool isRecurrent;
  final int plannedCents;
  final int? archivedAfterMonths;

  const _DemoCategory(
    this.name,
    this.type,
    this.iconCode,
    this.colorValue, {
    this.isRecurrent = false,
    this.plannedCents = 0,
    this.archivedAfterMonths,
  });
}

const _categories = [
  _DemoCategory(DemoText.salary, CategoryType.income, 0xe6f4, 0xFF43A047, isRecurrent: true, plannedCents: 420000),
  _DemoCategory(DemoText.freelance, CategoryType.income, 0xe67f, 0xFF00897B),
  _DemoCategory(DemoText.giftsReceived, CategoryType.income, 0xe13e, 0xFFD81B60),
  _DemoCategory(DemoText.rent, CategoryType.expense, 0xf107, 0xFF3949AB, isRecurrent: true, plannedCents: 135000),
  _DemoCategory(DemoText.groceries, CategoryType.expense, 0xf37f, 0xFFFB8C00, isRecurrent: true, plannedCents: 60000),
  _DemoCategory(DemoText.restaurants, CategoryType.expense, 0xf316, 0xFFE53935, plannedCents: 15000),
  _DemoCategory(DemoText.car, CategoryType.expense, 0xefc6, 0xFF546E7A, plannedCents: 18000),
  _DemoCategory(DemoText.utilities, CategoryType.expense, 0xeedd, 0xFFFFB300, isRecurrent: true, plannedCents: 13000),
  _DemoCategory(DemoText.internet, CategoryType.expense, 0xe6e7, 0xFF00ACC1, isRecurrent: true, plannedCents: 4990),
  _DemoCategory(DemoText.health, CategoryType.expense, 0xf17e, 0xFF8E24AA, plannedCents: 8000),
  _DemoCategory(DemoText.entertainment, CategoryType.expense, 0xf1f5, 0xFFD81B60, plannedCents: 5000),
  _DemoCategory(DemoText.travel, CategoryType.expense, 0xf085, 0xFF1E88E5),
  _DemoCategory(
    DemoText.gym,
    CategoryType.expense,
    0xe28d,
    0xFF6D4C41,
    isRecurrent: true,
    plannedCents: 2990,
    archivedAfterMonths: 6,
  ),
  _DemoCategory(
    DemoText.scooterInsurance,
    CategoryType.expense,
    0xf2ef,
    0xFF00897B,
    isRecurrent: true,
    plannedCents: 3500,
    archivedAfterMonths: 13,
  ),
  _DemoCategory(DemoText.carLoan, CategoryType.debt, 0xee32, 0xFF546E7A, isRecurrent: true, plannedCents: 25000),
  _DemoCategory(DemoText.emergencyFund, CategoryType.saving, 0xf336, 0xFF43A047, isRecurrent: true, plannedCents: 40000),
  _DemoCategory(DemoText.vacationFund, CategoryType.saving, 0xf085, 0xFF6D4C41, isRecurrent: true, plannedCents: 15000),
];

// ---------------------------------------------------------------------------
// Demo data
// ---------------------------------------------------------------------------

class DemoData {
  static const int monthCount = 18;
  static const int _cardClosingDay = 23;
  static const int _randomSeed = 42;
  static const int _interestMonths = 3;
  static const double _interestRate = 0.006;
  static const List<double?> _stockRates = [0.021, -0.013, 0.034, null, 0.017, -0.042, 0.028, 0.012, 0.039, -0.009];
  static const List<double> _cryptoRates = [0.12, -0.21, 0.08, -0.16, 0.19, -0.11, -0.07, 0.14];

  final LocalStore _store;
  final AccountService _accounts;
  final CategoryService _categoryService;
  final TransactionService _transactions;
  final PlanService _plans;
  final ReconciliationService _reconciliation;
  final Random _random = Random(_randomSeed);
  final DateTime _today = DateTime.now();
  final Map<DemoText, String> _categoryIds = {};
  late final List<BudgetMonth> _months = _lastMonths();
  late final String _checking;
  late final String _card;
  late final String _savings;
  late final String _stocks;
  late final String _crypto;

  DemoData(this._store)
    : _accounts = AccountService(_store, const NullLogService()),
      _categoryService = CategoryService(_store, const NullLogService()),
      _transactions = TransactionService(_store, const NullLogService()),
      _plans = PlanService(_store, const NullLogService()),
      _reconciliation = ReconciliationService(_store, const NullLogService());

  void fill() {
    _createAccounts();
    _createCategories();
    for (final (index, month) in _months.indexed) {
      final cardDebtCents = -_balanceCents(_card);
      _addBudget(month, index);
      _addTransfers(month);
      if (cardDebtCents > 0) _transfer(_card, cardDebtCents, month, 25, DemoText.cardPayment);
      _addOccasional(month, monthsAgo: monthCount - 1 - index);
      _closeMonth(month, index);
    }
    for (final category in _categories) {
      if (category.archivedAfterMonths != null) _done(_categoryService.archive(_categoryIds[category.name]!));
    }
  }

  // ---------------------------------------------------------------------------
  // Accounts and categories
  // ---------------------------------------------------------------------------

  void _createAccounts() {
    _checking = _createAccount(DemoText.checking, 320000, 0xee32, 0xFF1E88E5);
    _card = _createAccount(DemoText.creditCard, 0, 0xe19f, 0xFF3949AB, closingDay: _cardClosingDay);
    _savings = _createAccount(DemoText.savings, 500000, 0xf336, 0xFF43A047, onBudget: false);
    _stocks = _createAccount(DemoText.stocks, 1000000, 0xe67f, 0xFF8E24AA, onBudget: false);
    _crypto = _createAccount(DemoText.crypto, 150000, 0xf06bc, 0xFFFB8C00, onBudget: false);
    _done(_accounts.setAssetClasses(_savings, [AssetClass.savings.code]));
    _done(_accounts.setAssetClasses(_stocks, [AssetClass.stocks.code]));
    _done(_accounts.setAssetClasses(_crypto, [AssetClass.crypto.code]));
  }

  String _createAccount(
    DemoText name,
    int initialBalanceCents,
    int iconCode,
    int colorValue, {
    bool onBudget = true,
    int? closingDay,
  }) => _done(
    _accounts.create(
      name: _nameOf(name),
      startDate: '${_months.first}-01',
      initialBalanceCents: initialBalanceCents,
      iconCode: iconCode,
      colorValue: colorValue,
      onBudget: onBudget,
      closingDay: closingDay,
    ),
  ).id;

  void _createCategories() {
    for (final category in _categories) {
      final id = _done(
        _categoryService.create(
          name: _nameOf(category.name),
          type: category.type.name,
          isRecurrent: category.isRecurrent,
          iconCode: category.iconCode,
          colorValue: category.colorValue,
        ),
      ).id;
      _categoryIds[category.name] = id;
      if (category.plannedCents > 0) {
        _plan(id, category.plannedCents, _months.take(category.archivedAfterMonths ?? monthCount));
      }
    }
    _plan(_stocks, 20000, _months);
    _plan(_crypto, 5000, _months);
  }

  void _plan(String id, int cents, Iterable<BudgetMonth> months) {
    for (final month in months) {
      _done(_plans.setPlanned(categoryId: id, month: month.toString(), amountCents: cents));
    }
  }

  // ---------------------------------------------------------------------------
  // Transactions of a month
  // ---------------------------------------------------------------------------

  void _addBudget(BudgetMonth month, int index) {
    _add(_checking, DemoText.salary, 420000, month, 1, DemoText.employer);
    _add(_checking, DemoText.rent, -135000, month, 3, DemoText.landlord);
    _add(_checking, DemoText.utilities, -(9000 + _random.nextInt(5000)), month, 10, DemoText.powerCompany);
    _add(_checking, DemoText.internet, -4990, month, 12, DemoText.internetProvider);
    _add(_checking, DemoText.carLoan, -25000, month, 15, DemoText.carLender);
    if (_random.nextInt(4) == 0) {
      _add(_checking, DemoText.freelance, _amountCents(300, 900), month, 20, DemoText.client);
    }
    _addMany(DemoText.groceries, 6 + _random.nextInt(4), 25, 110, month, DemoText.market);
    _addMany(DemoText.restaurants, 2 + _random.nextInt(3), 20, 70, month, DemoText.bistro);
    _addMany(DemoText.car, 2 + _random.nextInt(2), 40, 80, month, DemoText.gasStation);
    _addMany(DemoText.health, _random.nextInt(3), 15, 120, month, DemoText.pharmacy);
    _addMany(DemoText.entertainment, 1 + _random.nextInt(2), 10, 40, month, DemoText.cinema);
    for (final category in _categories) {
      if (index < (category.archivedAfterMonths ?? 0)) {
        _add(_checking, category.name, -category.plannedCents, month, 8, category.name);
      }
    }
  }

  void _addTransfers(BudgetMonth month) {
    _transfer(_savings, 40000, month, 5, DemoText.monthlySaving, category: DemoText.emergencyFund);
    _transfer(_savings, 15000, month, 5, DemoText.monthlySaving, category: DemoText.vacationFund);
    _transfer(_stocks, 20000, month, 6, DemoText.monthlyInvestment);
    _transfer(_crypto, 5000, month, 6, DemoText.monthlyInvestment);
  }

  void _addOccasional(BudgetMonth month, {required int monthsAgo}) {
    switch (monthsAgo) {
      case 10:
        _add(_card, DemoText.travel, -45000, month, 14, DemoText.weekendTrip);
      case 5:
        _add(_card, DemoText.travel, -180000, month, 8, DemoText.airline);
      case 4:
        _transfer(_checking, 60000, month, 18, DemoText.partialSale, from: _crypto);
      case 1:
        _add(_checking, DemoText.giftsReceived, 20000, month, 24, DemoText.family);
    }
  }

  void _closeMonth(BudgetMonth month, int index) {
    final date = _date(month, DateTime.utc(month.year, month.month + 1, 0).day);
    if (date == null) return;

    if ((index + 1) % _interestMonths == 0) {
      _done(
        _transactions.create(
          accountId: _savings,
          amountCents: (_balanceCents(_savings) * _interestRate).round(),
          date: date,
          payee: _nameOf(DemoText.interest),
        ),
      );
    }
    _reconcile(_checking, date, 0);
    _reconcile(_card, date, 0);
    if (_stockRates[index % _stockRates.length] case final rate?) _reconcile(_stocks, date, rate);
    _reconcile(_crypto, date, _cryptoRates[index % _cryptoRates.length]);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _add(String accountId, DemoText category, int cents, BudgetMonth month, int day, DemoText payee) {
    final date = _date(month, day);
    if (date == null) return;
    _done(
      _transactions.create(
        accountId: accountId,
        amountCents: cents,
        date: date,
        categoryId: _categoryIds[category],
        payee: _nameOf(payee),
      ),
    );
  }

  void _addMany(DemoText category, int times, int minUnits, int maxUnits, BudgetMonth month, DemoText payee) {
    for (var index = 0; index < times; index++) {
      _add(_card, category, -_amountCents(minUnits, maxUnits), month, 1 + _random.nextInt(28), payee);
    }
  }

  void _transfer(String to, int cents, BudgetMonth month, int day, DemoText payee, {String? from, DemoText? category}) {
    final date = _date(month, day);
    if (date == null) return;
    _done(
      _transactions.createTransfer(
        fromAccountId: from ?? _checking,
        toAccountId: to,
        amountCents: cents,
        date: date,
        categoryId: _categoryIds[category],
        payee: _nameOf(payee),
      ),
    );
  }

  void _reconcile(String accountId, String date, double rate) => _done(
    _reconciliation.reconcile(
      accountId: accountId,
      statementBalanceCents: (_balanceCents(accountId) * (1 + rate)).round(),
      statementDate: date,
      adjust: true,
    ),
  );

  int _balanceCents(String accountId) => _accounts.balanceCents(_store.accounts.getById(accountId)!);

  int _amountCents(int minUnits, int maxUnits) =>
      (minUnits + _random.nextInt(maxUnits - minUnits)) * Money.centsPerUnit + _random.nextInt(Money.centsPerUnit);

  String _nameOf(DemoText text) => DomainStrings.current.demoName(text);

  String? _date(BudgetMonth month, int day) {
    if (!DateTime(month.year, month.month, day).isBefore(_today)) return null;
    return '$month-${day.toString().padLeft(2, '0')}';
  }

  List<BudgetMonth> _lastMonths() {
    var month = BudgetMonth(year: _today.year, month: _today.month);
    final months = [month];
    while (months.length < monthCount) {
      month = month.previous();
      months.add(month);
    }
    return months.reversed.toList();
  }

  T _done<T>(OpResult<T> result) => result.data ?? (throw StateError('Demo data failed: ${result.message}'));
}
