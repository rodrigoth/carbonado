import 'dart:convert';

import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_tool_call.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Lookup names and parameters
// ---------------------------------------------------------------------------

enum AiLookup {
  monthSummary(
    'month_summary',
    'Planned and actual amount per category for one budget month, with totals per type, the carry-over and the leftover.',
    {_month: 'Budget month, YYYY-MM'},
    {_month},
  ),
  yearOverview(
    'year_overview',
    'Planned and actual amounts per category for one budget year. Each list has 12 amounts, January to December.',
    {_year: 'Year, YYYY'},
    {_year},
  ),
  accounts('accounts', 'Name and current balance of each account, and whether it is on budget.', {}, {}),
  netWorth('net_worth', 'Net worth at the end of each month of one year.', {_year: 'Year, YYYY'}, {_year}),
  transactions(
    'transactions',
    'Transactions, newest first. count and total cover every match, but only the newest are listed: '
        'when shown is lower than count, the list is partial. Expenses are negative.',
    {
      _month: 'Budget month, YYYY-MM',
      _from: 'First day, YYYY-MM-DD',
      _to: 'Last day, YYYY-MM-DD',
      _category: 'Exact category name',
      _account: 'Exact account name',
      _payee: 'Text that the payee contains',
    },
    {},
  );

  static const String _month = 'month';
  static const String _year = 'year';
  static const String _from = 'from';
  static const String _to = 'to';
  static const String _category = 'category';
  static const String _account = 'account';
  static const String _payee = 'payee';

  final String id;
  final String description;
  final Map<String, String> parameters;
  final Set<String> requiredParameters;

  const AiLookup(this.id, this.description, this.parameters, this.requiredParameters);

  static AiLookup? find(String id) => values.where((lookup) => lookup.id == id).firstOrNull;

  Map<String, dynamic> toJson() => {
    'type': 'function',
    'function': {
      'name': id,
      'description': description,
      'parameters': {
        'type': 'object',
        'properties': {
          for (final MapEntry(key: name, value: text) in parameters.entries)
            name: {'type': 'string', 'description': text},
        },
        'required': requiredParameters.toList(),
      },
    },
  };
}

// ---------------------------------------------------------------------------
// Read-only budget lookups for the model
// ---------------------------------------------------------------------------

class AiLookups {
  final AccountService _accounts;
  final BudgetService _budget;
  final CategoryService _categories;
  final TransactionService _transactions;
  final AiSettingsService _settings;
  final LogService _log;

  AiLookups(LocalStore store, this._settings, this._log)
    : _accounts = AccountService(store, _log),
      _budget = BudgetService(store, _log),
      _categories = CategoryService(store, _log),
      _transactions = TransactionService(store, _log);

  String run(AiToolCall call) {
    final lookup = AiLookup.find(call.name);
    final arguments = _decode(call.arguments);
    if (lookup == null || arguments == null) {
      _log.warn('AI lookup rejected: ${lookup == null ? 'unknown name' : 'unreadable arguments of ${lookup.id}'}');
      return jsonEncode(_error(lookup == null ? 'Unknown function' : 'The arguments are not a JSON object'));
    }
    _log.info('AI lookup ${lookup.id}');
    String? text(String name) => switch ('${arguments[name] ?? ''}'.trim()) {
      '' => null,
      final value => value,
    };
    return jsonEncode(switch (lookup) {
      AiLookup.monthSummary => _monthSummary(text(AiLookup._month) ?? ''),
      AiLookup.yearOverview => _yearOverview(text(AiLookup._year) ?? ''),
      AiLookup.accounts => _accountList(),
      AiLookup.netWorth => _netWorth(text(AiLookup._year) ?? ''),
      AiLookup.transactions => _transactionList(
        month: text(AiLookup._month),
        from: text(AiLookup._from),
        to: text(AiLookup._to),
        category: text(AiLookup._category),
        account: text(AiLookup._account),
        payee: text(AiLookup._payee),
      ),
    });
  }

  // ---------------------------------------------------------------------------
  // Lookups
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _monthSummary(String month) => _resultOf(
    _budget.month(month),
    (summary) => {
      'month': '${summary.month}',
      'carry_in': _units(summary.carryInCents),
      'starting_balances': _units(summary.startingBalancesCents),
      'adjustments': _units(summary.adjustmentsCents),
      'leftover': _units(summary.leftoverCents),
      'totals': {
        'income': _totals(summary.income),
        'debt': _totals(summary.debt),
        'expense': _totals(summary.expense),
        'saving': _totals(summary.saving),
      },
      'categories': [
        for (final line in summary.lines)
          {
            'name': line.name,
            'type': line.type.name,
            'planned': _units(line.plannedCents),
            'actual': _units(line.realCents),
          },
      ],
    },
  );

  Map<String, dynamic> _yearOverview(String year) => _resultOf(
    _budget.year(year),
    (overview) => {
      'year': overview.year,
      'categories': [
        for (final line in overview.lines)
          {
            'name': line.name,
            'type': line.type.name,
            'planned': [for (final month in line.months) _units(month.plannedCents)],
            'actual': [for (final month in line.months) _units(month.realCents)],
          },
      ],
    },
  );

  Map<String, dynamic> _accountList() => {
    'accounts': [
      for (final account in _accounts.list())
        {
          'name': account.name,
          'balance': _units(_accounts.balanceCents(account)),
          'on_budget': account.onBudget,
        },
    ],
  };

  Map<String, dynamic> _netWorth(String year) => _resultOf(
    _accounts.monthEndNetWorth(year),
    (months) => {
      'months': [
        for (final month in months)
          {
            'month': '${month.month}',
            'on_budget': _units(month.netWorth.onBudgetCents),
            'off_budget': _units(month.netWorth.offBudgetCents),
            'total': _units(month.netWorth.totalCents),
          },
      ],
    },
  );

  Map<String, dynamic> _transactionList({
    String? month,
    String? from,
    String? to,
    String? category,
    String? account,
    String? payee,
  }) {
    final budgetMonth = month == null ? null : BudgetMonth.tryParse(month);
    if (month != null && budgetMonth == null) return _error('The month must be YYYY-MM');
    final fromMs = from == null ? null : DayDate.parseToMs(from);
    final toMs = to == null ? null : DayDate.parseToMs(to);
    if ((from != null && fromMs == null) || (to != null && toMs == null)) {
      return _error('Dates must be YYYY-MM-DD');
    }
    final categoryNames = {for (final item in _categories.list()) item.id: item.name};
    final accountNames = {for (final item in _accounts.list()) item.id: item.name};
    final categoryIds = _idsNamed(categoryNames, category);
    final accountIds = _idsNamed(accountNames, account);
    if (category != null && categoryIds.isEmpty) return _error('No category has this name');
    if (account != null && accountIds.isEmpty) return _error('No account has this name');

    final payeePart = payee?.toLowerCase();
    bool matches(Transaction transaction) =>
        (budgetMonth == null || _budgetMonthOf(transaction) == budgetMonth) &&
        (fromMs == null || transaction.dateOccurred >= fromMs) &&
        (toMs == null || transaction.dateOccurred <= toMs) &&
        (category == null || categoryIds.contains(transaction.categoryId)) &&
        (account == null || accountIds.contains(transaction.accountId)) &&
        (payeePart == null || transaction.payee.toLowerCase().contains(payeePart));

    final found = _transactions.list().reversed.where(matches).toList();
    final shown = found.take(_settings.limit(AiLimit.transactions)).toList();
    return {
      'count': found.length,
      'shown': shown.length,
      'total': _units(found.fold(0, (sum, transaction) => sum + transaction.amountCents)),
      'transactions': [
        for (final transaction in shown)
          {
            'date': DayDate.format(transaction.dateOccurred),
            'budget_month': '${_budgetMonthOf(transaction)}',
            'amount': _units(transaction.amountCents),
            'payee': transaction.payee,
            'category': ?categoryNames[transaction.categoryId],
            'account': ?accountNames[transaction.accountId],
            'transfer_account': ?accountNames[transaction.transferAccountId],
          },
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Map<String, dynamic>? _decode(String arguments) {
    if (arguments.trim().isEmpty) return const {};
    try {
      final json = jsonDecode(arguments);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  Map<String, dynamic> _resultOf<T>(OpResult<T> result, Map<String, dynamic> Function(T data) convert) =>
      result.map(convert).data ?? _error(result.message ?? '');

  Map<String, dynamic> _error(String message) => {'error': message};

  Map<String, dynamic> _totals(PlanTotals totals) => {
    'planned': _units(totals.plannedCents),
    'actual': _units(totals.realCents),
  };

  Set<String> _idsNamed(Map<String, String> names, String? name) => {
    for (final MapEntry(key: id, value: itemName) in names.entries)
      if (itemName.toLowerCase() == name?.toLowerCase()) id,
  };

  BudgetMonth _budgetMonthOf(Transaction transaction) =>
      BudgetMonth(year: transaction.budgetYear, month: transaction.budgetMonth);

  double _units(int cents) => cents / Money.centsPerUnit;
}
