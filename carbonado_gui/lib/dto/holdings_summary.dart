import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Holdings of an account shown on its tile
// ---------------------------------------------------------------------------

class HoldingsSummary {
  final int count;
  final BudgetMonth? lastMonth;

  const HoldingsSummary({required this.count, this.lastMonth});
}
