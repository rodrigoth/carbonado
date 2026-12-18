// ---------------------------------------------------------------------------
// Transaction usage for one account
// ---------------------------------------------------------------------------

class AccountUsage {
  final String accountId;
  final int transactionCount;
  final int lastUsedMs;
  final int unreconciledCount;
  final int totalCents;

  const AccountUsage({
    required this.accountId,
    required this.transactionCount,
    required this.lastUsedMs,
    required this.unreconciledCount,
    required this.totalCents,
  });
}
