import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Performance of one investment in one calendar month
// ---------------------------------------------------------------------------

class PerformanceMonth {
  final BudgetMonth month;
  final int transfersCents;
  final int gainCents;
  final int putInCents;
  final int valueCents;

  const PerformanceMonth({
    required this.month,
    required this.transfersCents,
    required this.gainCents,
    required this.putInCents,
    required this.valueCents,
  });
}

// ---------------------------------------------------------------------------
// Performance of one investment since its start date
// ---------------------------------------------------------------------------

class AccountPerformance {
  final List<PerformanceMonth> months;

  const AccountPerformance({required this.months});

  int get valueCents => months.last.valueCents;

  int get putInCents => months.last.putInCents;

  int get gainCents => valueCents - putInCents;

  double? get gainRate => putInCents > 0 ? gainCents / putInCents : null;
}
