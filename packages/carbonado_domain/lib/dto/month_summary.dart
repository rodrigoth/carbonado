import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/category.dart';

// ---------------------------------------------------------------------------
// Planned vs real for one category
// ---------------------------------------------------------------------------

class CategoryLine {
  final String categoryId;
  final String name;
  final CategoryType type;
  final int plannedCents;
  final int realCents;
  final bool isAccount;

  const CategoryLine({
    required this.categoryId,
    required this.name,
    required this.type,
    required this.plannedCents,
    required this.realCents,
    this.isAccount = false,
  });

  int get remainingCents => type.remainingCents(plannedCents: plannedCents, realCents: realCents);
}

// ---------------------------------------------------------------------------
// Planned vs real totals for one category type
// ---------------------------------------------------------------------------

class PlanTotals {
  final CategoryType type;
  final int plannedCents;
  final int realCents;

  const PlanTotals({required this.type, required this.plannedCents, required this.realCents});

  int get remainingCents => type.remainingCents(plannedCents: plannedCents, realCents: realCents);
}

// ---------------------------------------------------------------------------
// Month summary
// ---------------------------------------------------------------------------

class MonthSummary {
  final BudgetMonth month;
  final int carryInCents;
  final int startingBalancesCents;
  final int adjustmentsCents;
  final List<CategoryLine> lines;
  final PlanTotals income;
  final PlanTotals debt;
  final PlanTotals expense;
  final PlanTotals saving;

  const MonthSummary({
    required this.month,
    required this.carryInCents,
    required this.startingBalancesCents,
    required this.adjustmentsCents,
    required this.lines,
    required this.income,
    required this.debt,
    required this.expense,
    required this.saving,
  });

  int get leftoverCents =>
      carryInCents + startingBalancesCents + adjustmentsCents + income.realCents - debt.realCents - expense.realCents - saving.realCents;
}
