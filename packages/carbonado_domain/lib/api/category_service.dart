import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/category_stats.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Category service
// ---------------------------------------------------------------------------

class CategoryService {
  static const int averageMonths = BudgetMonth.monthsInYear;

  final LocalStore _store;
  final LogService _log;

  CategoryService(this._store, this._log);

  List<Category> list() => _store.categories.getAll();

  List<Category> listUserCategories() => list().where((category) => !category.isSystem).toList();

  List<Category> listUnarchivedCategories() => listUserCategories().where((category) => !category.archived).toList();

  OpResult<List<CategoryStats>> stats(String month) {
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return _invalid(DateStrings.invalidBudgetMonth(month), 'Category stats rejected: bad month "$month"');
    }
    final usage = {
      for (final row in _store.transactions.usageByCategory(
        from: BudgetMonth(year: budgetMonth.year - 1, month: budgetMonth.month),
        to: budgetMonth.previous(),
        upTo: budgetMonth,
      ))
        row.categoryId: row,
    };
    return OpResult.okData([
      for (final category in listUserCategories())
        switch (usage[category.id]) {
          null => CategoryStats(categoryId: category.id),
          final row => CategoryStats(
            categoryId: category.id,
            transactionCount: row.transactionCount,
            lastUsedMs: row.lastUsedMs,
            monthlyAverageCents: _monthlyAverage(category.type, row.rangeCents, budgetMonth.sortKey - row.firstMonthKey),
            yearCents: _real(category.type, row.yearCents),
          ),
        },
    ]);
  }

  OpResult<Category> create({
    required String name,
    required String type,
    bool isRecurrent = false,
    int iconCode = Category.defaultIconCode,
    int colorValue = Category.defaultColorValue,
    String note = '',
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return _invalid(CategoryStrings.nameEmpty, 'Category create rejected: empty name');
    }
    if (trimmed.length > Category.nameMaxLength) {
      return _nameTooLong('Category create rejected: name has ${trimmed.length} chars');
    }
    final trimmedNote = note.trim();
    if (trimmedNote.length > Category.noteMaxLength) {
      return _noteTooLong('Category create rejected: note has ${trimmedNote.length} chars');
    }
    final categoryType = CategoryType.values.asNameMap()[type.trim()];
    if (categoryType == null) {
      return _invalid(
        CategoryStrings.unknownType(type, CategoryType.values.map((value) => value.name).toList()),
        'Category create rejected: unknown type "$type"',
      );
    }
    final category = Category(
      id: newId(),
      name: trimmed,
      iconCode: iconCode,
      colorValue: colorValue,
      note: trimmedNote,
      isRecurrent: isRecurrent,
      type: categoryType,
    );
    return runWrite(_log, 'Category create ${category.id}', () => _store.categories.save(category));
  }

  OpResult<Category> update(
    String id, {
    String? name,
    bool? isRecurrent,
    int? iconCode,
    int? colorValue,
    String? note,
  }) {
    final category = _active(id);
    if (category == null) {
      return _notFound(id);
    }
    if (category.isSystem) {
      return _systemLocked(id);
    }
    final trimmed = name?.trim();
    if (trimmed != null && trimmed.isEmpty) {
      return _invalid(CategoryStrings.nameEmpty, 'Category update $id rejected: empty name');
    }
    if (trimmed != null && trimmed.length > Category.nameMaxLength) {
      return _nameTooLong('Category update $id rejected: name has ${trimmed.length} chars');
    }
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.length > Category.noteMaxLength) {
      return _noteTooLong('Category update $id rejected: note has ${trimmedNote.length} chars');
    }
    return runWrite(
      _log,
      'Category update $id',
      () => _store.categories.save(
        category.copyWith(
          name: trimmed,
          isRecurrent: isRecurrent,
          iconCode: iconCode,
          colorValue: colorValue,
          note: trimmedNote,
        ),
      ),
    );
  }

  OpResult<Category> rename(String id, String name) {
    final category = _active(id);
    if (category == null) {
      return _notFound(id);
    }
    if (category.isSystem) {
      return _systemLocked(id);
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return _invalid(CategoryStrings.nameEmpty, 'Category rename $id rejected: empty name');
    }
    if (trimmed.length > Category.nameMaxLength) {
      return _nameTooLong('Category rename $id rejected: name has ${trimmed.length} chars');
    }
    return runWrite(_log, 'Category rename $id', () => _store.categories.save(category.copyWith(name: trimmed)));
  }

  OpResult<Category> archive(String id) {
    final category = _active(id);
    if (category == null) {
      return _notFound(id);
    }
    if (category.isSystem) {
      return _systemLocked(id);
    }
    final now = DateTime.now();
    final laterPeriods = _store.categoryPeriods.query(
      'deleted = 0 AND category_id = ? AND year * ${BudgetMonth.monthsInYear} + month > ?',
      [id, BudgetMonth(year: now.year, month: now.month).sortKey],
    );
    return runWrite(
      _log,
      'Category archive $id with ${laterPeriods.length} later periods',
      () => _store.database.transaction(() {
        for (final period in laterPeriods) {
          _store.categoryPeriods.softDelete(period.id);
        }
        return _store.categories.save(category.copyWith(archived: true));
      }),
    );
  }

  OpResult<Category> restore(String id) {
    final category = _active(id);
    if (category == null) {
      return _notFound(id);
    }
    return runWrite(_log, 'Category restore $id', () => _store.categories.save(category.copyWith(archived: false)));
  }

  OpResult<void> delete(String id) {
    final category = _active(id);
    if (category == null) {
      return _notFound(id);
    }
    if (category.isSystem) {
      return _systemLocked(id);
    }
    final usedByTransactions = _store.transactions.query('deleted = 0 AND category_id = ? LIMIT 1', [id]);
    final usedByPeriods = _store.categoryPeriods.query(
      'deleted = 0 AND category_id = ? AND planned_cents <> 0 LIMIT 1',
      [id],
    );
    if (usedByTransactions.isNotEmpty || usedByPeriods.isNotEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.objectInUse,
        message: CategoryStrings.inUse,
        detail: 'Category delete $id rejected: referenced by transactions or non-zero periods',
      );
    }
    final zeroPeriods = _store.categoryPeriods.query('deleted = 0 AND category_id = ?', [id]);
    return runWrite(_log, 'Category delete $id with ${zeroPeriods.length} zero periods', () {
      _store.database.transaction(() {
        for (final period in zeroPeriods) {
          _store.categoryPeriods.softDelete(period.id);
        }
        _store.categories.softDelete(id);
      });
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  int? _monthlyAverage(CategoryType type, int rangeCents, int monthsUsed) {
    final months = monthsUsed < averageMonths ? monthsUsed : averageMonths;
    return months <= 0 ? null : (_real(type, rangeCents) / months).round();
  }

  int _real(CategoryType type, int signedCents) => type == CategoryType.income ? signedCents : -signedCents;

  Category? _active(String id) {
    final category = _store.categories.getById(id);
    return category == null || category.deleted ? null : category;
  }

  OpResult<T> _notFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: CategoryStrings.notFound,
    detail: 'Category $id not found or deleted',
  );

  OpResult<T> _systemLocked<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: CategoryStrings.systemLocked,
    detail: 'Category $id rejected: system category',
  );

  OpResult<T> _nameTooLong<T>(String detail) => _invalid(CategoryStrings.nameTooLong(Category.nameMaxLength), detail);

  OpResult<T> _noteTooLong<T>(String detail) => _invalid(CategoryStrings.noteTooLong(Category.noteMaxLength), detail);

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);
}
