import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Transactions filter
// ---------------------------------------------------------------------------

class TransactionsFilter {
  final String? accountId;
  final String? categoryId;
  final BudgetMonth? month;
  final int? year;

  const TransactionsFilter({this.accountId, this.categoryId, this.month, this.year});
}
