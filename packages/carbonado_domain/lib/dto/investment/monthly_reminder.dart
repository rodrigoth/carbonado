import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Accounts with amounts entered for a month
// ---------------------------------------------------------------------------

class MonthlyReminder {
  final BudgetMonth month;
  final int updatedCount;
  final int accountCount;

  const MonthlyReminder({required this.month, required this.updatedCount, required this.accountCount});
}
