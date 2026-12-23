import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Reconciled month whose balance is not the total of its holdings
// ---------------------------------------------------------------------------

class LockedMonth {
  final String accountName;
  final BudgetMonth month;
  final int balanceCents;
  final int holdingsCents;

  const LockedMonth({
    required this.accountName,
    required this.month,
    required this.balanceCents,
    required this.holdingsCents,
  });
}
