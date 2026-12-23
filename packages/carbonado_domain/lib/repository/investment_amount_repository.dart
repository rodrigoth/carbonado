import 'package:carbonado_domain/database/schema.dart';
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

  static Map<String, dynamic> _toJson(InvestmentAmount amount) => amount.toJson();
}
