import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/investment.dart';

// ---------------------------------------------------------------------------
// Holding with its last known amount for a month
// ---------------------------------------------------------------------------

class InvestmentPosition {
  final Investment investment;
  final int? amountCents;
  final BudgetMonth? amountMonth;

  const InvestmentPosition({required this.investment, this.amountCents, this.amountMonth});

  bool get isSold => amountCents == 0;
}
