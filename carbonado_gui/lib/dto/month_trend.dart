// ---------------------------------------------------------------------------
// Amounts per category type for one month of the dashboard trend
// ---------------------------------------------------------------------------

class MonthTrend {
  final int month;
  final int incomeCents;
  final int expenseCents;
  final int debtCents;
  final int savingCents;
  final bool isPlanned;

  const MonthTrend({
    required this.month,
    required this.incomeCents,
    required this.expenseCents,
    required this.debtCents,
    required this.savingCents,
    required this.isPlanned,
  });
}
