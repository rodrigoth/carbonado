// ---------------------------------------------------------------------------
// Transaction usage for one account
// ---------------------------------------------------------------------------

class AccountUsage {
  final String accountId;
  final int transactionCount;
  final int lastUsedMs;
  final int? lastImportedMs;
  final int unreconciledCount;
  final int totalCents;

  const AccountUsage({
    required this.accountId,
    required this.transactionCount,
    required this.lastUsedMs,
    this.lastImportedMs,
    required this.unreconciledCount,
    required this.totalCents,
  });
}
