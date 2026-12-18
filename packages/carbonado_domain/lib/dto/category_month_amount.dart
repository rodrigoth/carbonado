// ---------------------------------------------------------------------------
// Signed transaction total for one category and month
// ---------------------------------------------------------------------------

class CategoryMonthAmount {
  final String categoryId;
  final int month;
  final int amountCents;

  const CategoryMonthAmount({required this.categoryId, required this.month, required this.amountCents});
}
