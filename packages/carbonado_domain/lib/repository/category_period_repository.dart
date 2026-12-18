import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Category period repository
// ---------------------------------------------------------------------------

class CategoryPeriodRepository extends SyncedRepository<CategoryPeriod> {
  CategoryPeriodRepository({required super.database, required super.blockWriter})
    : super(table: Tables.categoryPeriods, fromJson: CategoryPeriod.fromJson, toJson: _toJson);

  List<int> years() => database.db
      .select('SELECT DISTINCT year FROM ${Tables.categoryPeriods} WHERE deleted = 0')
      .map((row) => row['year'] as int)
      .toList();

  static Map<String, dynamic> _toJson(CategoryPeriod period) => period.toJson();
}
