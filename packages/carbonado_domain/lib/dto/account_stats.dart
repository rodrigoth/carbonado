// ---------------------------------------------------------------------------
// Balance and usage statistics for one account
// ---------------------------------------------------------------------------

class AccountStats {
  final String accountId;
  final int balanceCents;
  final int transactionCount;
  final int? lastUsedMs;
  final int unreconciledCount;

  const AccountStats({
    required this.accountId,
    required this.balanceCents,
    this.transactionCount = 0,
    this.lastUsedMs,
    this.unreconciledCount = 0,
  });
}
