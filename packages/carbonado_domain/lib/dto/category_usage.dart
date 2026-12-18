// ---------------------------------------------------------------------------
// Signed transaction usage for one category
// ---------------------------------------------------------------------------

class CategoryUsage {
  final String categoryId;
  final int transactionCount;
  final int firstMonthKey;
  final int lastUsedMs;
  final int rangeCents;
  final int yearCents;

  const CategoryUsage({
    required this.categoryId,
    required this.transactionCount,
    required this.firstMonthKey,
    required this.lastUsedMs,
    required this.rangeCents,
    required this.yearCents,
  });
}
