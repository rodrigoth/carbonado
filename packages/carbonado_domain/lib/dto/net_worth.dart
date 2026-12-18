import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Net worth split by budget
// ---------------------------------------------------------------------------

class NetWorth {
  final int onBudgetCents;
  final int offBudgetCents;

  const NetWorth({required this.onBudgetCents, required this.offBudgetCents});

  int get totalCents => onBudgetCents + offBudgetCents;
}

// ---------------------------------------------------------------------------
// Net worth at the end of one month
// ---------------------------------------------------------------------------

class MonthNetWorth {
  final BudgetMonth month;
  final NetWorth netWorth;

  const MonthNetWorth({required this.month, required this.netWorth});
}
