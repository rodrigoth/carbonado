import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/budget_setting.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Budget setting repository
// ---------------------------------------------------------------------------

class BudgetSettingRepository extends SyncedRepository<BudgetSetting> {
  static const String valueColumn = 'value';

  BudgetSettingRepository({required super.database, required super.blockWriter})
    : super(table: Tables.budgetSettings, fromJson: _fromJson, toJson: _toJson);

  // ---------------------------------------------------------------------------
  // Row mapping
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _toJson(BudgetSetting setting) => {
    SyncedRepository.idColumn: setting.key,
    valueColumn: setting.value,
    SyncedRepository.deletedColumn: SyncedRepository.deletedFalse,
  };

  static BudgetSetting _fromJson(Map<String, dynamic> json) =>
      BudgetSetting(key: json[SyncedRepository.idColumn] as String, value: json[valueColumn] as String);
}
