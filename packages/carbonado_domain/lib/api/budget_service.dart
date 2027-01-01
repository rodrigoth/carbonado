import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/dto/year_overview.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Budget service
// ---------------------------------------------------------------------------

class BudgetService {
  final LocalStore _store;
  final LogService _log;
  final PlanService _plans;

  BudgetService(this._store, this._log) : _plans = PlanService(_store, _log);

  OpResult<MonthSummary> month(String month) {
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: DateStrings.invalidBudgetMonth(month),
        detail: 'Month summary rejected: bad month "$month"',
      );
    }

    final planned = {for (final plan in _plans.listMonth(budgetMonth)) plan.categoryId: plan.plannedCents};
    final real = {
      for (final total in _store.transactions.sumByCategory(budgetMonth)) total.categoryId: total.amountCents,
    };
    final saved = {
      for (final total in _store.transactions.sumBySavingAccount(budgetMonth)) total.accountId: total.amountCents,
    };

    final lines = [
      for (final category in _userCategories())
        if (!category.archived || (planned[category.id] ?? 0) != 0 || real.containsKey(category.id))
          CategoryLine(
            categoryId: category.id,
            name: category.name,
            type: category.type,
            plannedCents: planned[category.id] ?? 0,
            realCents: _realFor(category.type, real[category.id] ?? 0),
          ),
      for (final account in _savingAccounts())
        if ((account.showInBudget && (!account.archived || (planned[account.id] ?? 0) != 0)) ||
            saved.containsKey(account.id))
          CategoryLine(
            categoryId: account.id,
            name: account.name,
            type: CategoryType.saving,
            plannedCents: planned[account.id] ?? 0,
            realCents: _realFor(CategoryType.saving, saved[account.id] ?? 0),
            isAccount: true,
          ),
    ];

    return OpResult.okData(
      MonthSummary(
        month: budgetMonth,
        carryInCents: _startingBalancesThrough(budgetMonth) + _store.transactions.sumBefore(budgetMonth),
        adjustmentsCents: real[Category.systemEnvelopeId] ?? 0,
        lines: lines,
        income: _totals(lines, CategoryType.income),
        debt: _totals(lines, CategoryType.debt),
        expense: _totals(lines, CategoryType.expense),
        saving: _totals(lines, CategoryType.saving),
      ),
    );
  }

  OpResult<YearOverview> year(String year) {
    final budgetYear = BudgetMonth.tryParseYear(year);
    if (budgetYear == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: DateStrings.invalidYear(year),
        detail: 'Year overview rejected: bad year "$year"',
      );
    }

    final planned = <String, Map<int, int>>{};
    for (final plan in _plans.listYear(budgetYear)) {
      (planned[plan.categoryId] ??= {})[plan.month] = plan.plannedCents;
    }
    final real = <String, Map<int, int>>{};
    for (final total in _store.transactions.sumByCategoryAndMonth(budgetYear)) {
      (real[total.categoryId] ??= {})[total.month] = total.amountCents;
    }
    for (final total in _store.transactions.sumBySavingAccountAndMonth(budgetYear)) {
      (real[total.accountId] ??= {})[total.month] = total.amountCents;
    }

    final lines = [
      for (final category in _userCategories())
        if (!category.archived ||
            (planned[category.id]?.values.any((cents) => cents != 0) ?? false) ||
            real.containsKey(category.id))
          YearCategoryLine(
            categoryId: category.id,
            name: category.name,
            type: category.type,
            months: [
              for (var month = 1; month <= BudgetMonth.monthsInYear; month++)
                MonthAmount(
                  month: month,
                  plannedCents: planned[category.id]?[month] ?? 0,
                  realCents: _realFor(category.type, real[category.id]?[month] ?? 0),
                ),
            ],
          ),
      for (final account in _savingAccounts())
        if ((account.showInBudget &&
                (!account.archived || (planned[account.id]?.values.any((cents) => cents != 0) ?? false))) ||
            real.containsKey(account.id))
          YearCategoryLine(
            categoryId: account.id,
            name: account.name,
            type: CategoryType.saving,
            months: [
              for (var month = 1; month <= BudgetMonth.monthsInYear; month++)
                MonthAmount(
                  month: month,
                  plannedCents: planned[account.id]?[month] ?? 0,
                  realCents: _realFor(CategoryType.saving, real[account.id]?[month] ?? 0),
                ),
            ],
            isAccount: true,
          ),
    ];

    return OpResult.okData(YearOverview(year: budgetYear, lines: lines));
  }

  List<int> years() => {
    DateTime.now().year,
    ..._store.transactions.budgetYears(),
    ..._store.categoryPeriods.years(),
  }.toList()..sort((a, b) => b.compareTo(a));

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<Category> _userCategories() =>
      _store.categories.getAll().where((category) => !category.isSystem).toList()..sort(Category.compareByTypeThenName);

  List<Account> _savingAccounts() =>
      _store.accounts.getAll().where((account) => !account.onBudget).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  int _realFor(CategoryType type, int signedCents) => type == CategoryType.income ? signedCents : -signedCents;

  PlanTotals _totals(List<CategoryLine> lines, CategoryType type) {
    final ofType = lines.where((line) => line.type == type);
    return PlanTotals(
      type: type,
      plannedCents: ofType.fold(0, (sum, line) => sum + line.plannedCents),
      realCents: ofType.fold(0, (sum, line) => sum + line.realCents),
    );
  }

  int _startingBalancesThrough(BudgetMonth month) => _store.accounts
      .getAll()
      .where((account) => account.onBudget && BudgetMonth.forDate(account.startDate).sortKey <= month.sortKey)
      .fold(0, (sum, account) => sum + account.initialBalanceCents);
}
