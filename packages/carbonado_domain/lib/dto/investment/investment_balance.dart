// ---------------------------------------------------------------------------
// Account balance before and after the holdings are updated
// ---------------------------------------------------------------------------

class InvestmentBalance {
  final int currentBalanceCents;
  final int newBalanceCents;

  const InvestmentBalance({required this.currentBalanceCents, required this.newBalanceCents});

  int get adjustmentCents => newBalanceCents - currentBalanceCents;
}
