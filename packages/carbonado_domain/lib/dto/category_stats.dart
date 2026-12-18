// ---------------------------------------------------------------------------
// Usage statistics for one category
// ---------------------------------------------------------------------------

class CategoryStats {
  final String categoryId;
  final int transactionCount;
  final int? lastUsedMs;
  final int? monthlyAverageCents;
  final int yearCents;

  const CategoryStats({
    required this.categoryId,
    this.transactionCount = 0,
    this.lastUsedMs,
    this.monthlyAverageCents,
    this.yearCents = 0,
  });
}
