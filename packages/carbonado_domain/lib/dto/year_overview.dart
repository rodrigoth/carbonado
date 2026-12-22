import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/entities/category.dart';

// ---------------------------------------------------------------------------
// Planned vs real for one month
// ---------------------------------------------------------------------------

class MonthAmount {
  final int month;
  final int plannedCents;
  final int realCents;

  const MonthAmount({required this.month, required this.plannedCents, required this.realCents});
}

// ---------------------------------------------------------------------------
// Planned vs real per month for one category
// ---------------------------------------------------------------------------

class YearCategoryLine {
  final String categoryId;
  final String name;
  final CategoryType type;
  final List<MonthAmount> months;
  final bool isAccount;

  const YearCategoryLine({
    required this.categoryId,
    required this.name,
    required this.type,
    required this.months,
    this.isAccount = false,
  });

  int get plannedCents => months.fold(0, (sum, amount) => sum + amount.plannedCents);

  int get realCents => months.fold(0, (sum, amount) => sum + amount.realCents);

  int get remainingCents => type.remainingCents(plannedCents: plannedCents, realCents: realCents);

  MonthAmount monthAmount(int month) => months[month - 1];
}

// ---------------------------------------------------------------------------
// Year overview
// ---------------------------------------------------------------------------

class YearOverview {
  final int year;
  final List<YearCategoryLine> lines;

  const YearOverview({required this.year, required this.lines});

  Iterable<YearCategoryLine> linesOf(CategoryType type) => lines.where((line) => line.type == type);

  PlanTotals totals(CategoryType type) => _sum(type, linesOf(type).expand((line) => line.months));

  PlanTotals monthTotals(CategoryType type, int month) => _sum(type, linesOf(type).map((line) => line.monthAmount(month)));

  PlanTotals _sum(CategoryType type, Iterable<MonthAmount> amounts) => PlanTotals(
    type: type,
    plannedCents: amounts.fold(0, (sum, amount) => sum + amount.plannedCents),
    realCents: amounts.fold(0, (sum, amount) => sum + amount.realCents),
  );
}
