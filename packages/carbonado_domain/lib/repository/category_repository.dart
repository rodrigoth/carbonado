import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Category repository
// ---------------------------------------------------------------------------

class CategoryRepository extends SyncedRepository<Category> {
  CategoryRepository({required super.database, required super.blockWriter})
    : super(table: Tables.categories, fromJson: Category.fromJson, toJson: _toJson);

  void ensureSystemEnvelope() {
    if (getById(Category.systemEnvelopeId) != null) {
      return;
    }
    save(
      const Category(
        id: Category.systemEnvelopeId,
        name: CategoryStrings.systemEnvelope,
        isSystem: true,
        type: CategoryType.saving,
      ),
    );
  }

  static Map<String, dynamic> _toJson(Category category) => category.toJson();
}
