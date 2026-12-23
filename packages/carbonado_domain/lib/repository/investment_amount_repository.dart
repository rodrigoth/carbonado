import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Investment amount repository
// ---------------------------------------------------------------------------

class InvestmentAmountRepository extends SyncedRepository<InvestmentAmount> {
  InvestmentAmountRepository({required super.database, required super.blockWriter})
    : super(table: Tables.investmentAmounts, fromJson: InvestmentAmount.fromJson, toJson: _toJson);

  static Map<String, dynamic> _toJson(InvestmentAmount amount) => amount.toJson();
}
