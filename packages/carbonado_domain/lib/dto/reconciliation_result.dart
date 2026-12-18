// ---------------------------------------------------------------------------
// Reconciliation result
// ---------------------------------------------------------------------------

class ReconciliationResult {
  final int statementBalanceCents;
  final int accountBalanceCents;
  final bool isReconciled;
  final int lockedCount;

  const ReconciliationResult({
    required this.statementBalanceCents,
    required this.accountBalanceCents,
    required this.isReconciled,
    required this.lockedCount,
  });

  int get differenceCents => statementBalanceCents - accountBalanceCents;

  int get adjustmentCents => isReconciled ? differenceCents : 0;
}
