import 'package:carbonado_domain/dto/budget_month.dart';

// ---------------------------------------------------------------------------
// Investment amount entity
// ---------------------------------------------------------------------------

class InvestmentAmount {
  static const String _idSeparator = ':';

  final String id;
  final String investmentId;
  final int month;
  final int year;
  final int amountCents;
  final bool deleted;

  const InvestmentAmount({
    required this.id,
    required this.investmentId,
    required this.month,
    required this.year,
    required this.amountCents,
    this.deleted = false,
  });

  factory InvestmentAmount.forMonth(String investmentId, BudgetMonth month, int amountCents) => InvestmentAmount(
    id: '$investmentId$_idSeparator$month',
    investmentId: investmentId,
    month: month.month,
    year: month.year,
    amountCents: amountCents,
  );

  BudgetMonth get period => BudgetMonth(year: year, month: month);

  @override
  bool operator ==(Object other) => other is InvestmentAmount && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'investment_id': investmentId,
    'month': month,
    'year': year,
    'amount_cents': amountCents,
    'deleted': deleted ? 1 : 0,
  };

  factory InvestmentAmount.fromJson(Map<String, dynamic> json) => InvestmentAmount(
    id: json['id'] as String,
    investmentId: json['investment_id'] as String,
    month: (json['month'] as num).toInt(),
    year: (json['year'] as num).toInt(),
    amountCents: (json['amount_cents'] as num).toInt(),
    deleted: ((json['deleted'] as num?)?.toInt() ?? 0) == 1,
  );
}
