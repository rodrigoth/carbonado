import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Investment repository
// ---------------------------------------------------------------------------

class InvestmentRepository extends SyncedRepository<Investment> {
  InvestmentRepository({required super.database, required super.blockWriter})
    : super(table: Tables.investments, fromJson: Investment.fromJson, toJson: _toJson);

  static Map<String, dynamic> _toJson(Investment investment) => investment.toJson();
}
