import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Investment amount repository
// ---------------------------------------------------------------------------

class InvestmentAmountRepository extends SyncedRepository<InvestmentAmount> {
  InvestmentAmountRepository({required super.database, required super.blockWriter})
    : super(table: Tables.investmentAmounts, fromJson: InvestmentAmount.fromJson, toJson: _toJson);

  List<InvestmentAmount> byAccount(String accountId) => query(
    'deleted = 0 AND investment_id IN '
    '(SELECT id FROM ${Tables.investments} WHERE deleted = 0 AND account_id = ?) ORDER BY year, month',
    [accountId],
  );

  List<BudgetMonth> monthsOf(String accountId) => database.db
      .select(
        'SELECT DISTINCT a.year AS year, a.month AS month FROM ${Tables.investmentAmounts} a '
        'JOIN ${Tables.investments} i ON i.id = a.investment_id WHERE i.account_id = ? ORDER BY a.year, a.month',
        [accountId],
      )
      .map((row) => BudgetMonth(year: row['year'] as int, month: row['month'] as int))
      .toList();

  static Map<String, dynamic> _toJson(InvestmentAmount amount) => amount.toJson();
}
