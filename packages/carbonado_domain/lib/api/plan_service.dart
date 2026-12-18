import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Plan service
// ---------------------------------------------------------------------------

class PlanService {
  static const String periodIdSeparator = ':';

  final LocalStore _store;
  final LogService _log;

  PlanService(this._store, this._log);

  static String periodId(String categoryId, BudgetMonth month) => '$categoryId$periodIdSeparator$month';

  OpResult<CategoryPeriod> setPlanned({required String categoryId, required String month, required int amountCents}) {
    final budgetMonth = BudgetMonth.tryParse(month);
    if (budgetMonth == null) {
      return _invalid(DateStrings.invalidBudgetMonth(month), 'Plan rejected: bad month "$month"');
    }
    if (amountCents < 0) {
      return _invalid(PlanStrings.amountNegative, 'Plan rejected: negative amount $amountCents');
    }
    final category = _store.categories.getById(categoryId);
    if (category == null || category.deleted) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: CategoryStrings.notFound,
        detail: 'Plan rejected: category $categoryId not found or deleted',
      );
    }
    if (category.isSystem) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: PlanStrings.systemEnvelope,
        detail: 'Plan rejected: system category $categoryId',
      );
    }
    return runWrite(
      _log,
      'Plan set $categoryId $budgetMonth',
      () => _store.categoryPeriods.save(_period(categoryId, budgetMonth, amountCents)),
    );
  }

  OpResult<List<CategoryPeriod>> copyRecurrent({required String from, required String to}) {
    final source = BudgetMonth.tryParse(from);
    if (source == null) {
      return _invalid(DateStrings.invalidBudgetMonth(from), 'Plan copy rejected: bad month "$from"');
    }
    final target = BudgetMonth.tryParse(to);
    if (target == null) {
      return _invalid(DateStrings.invalidBudgetMonth(to), 'Plan copy rejected: bad month "$to"');
    }

    final recurrent = _store.categories.getAll().where((category) => category.isRecurrent && !category.isSystem);
    final copies = [
      for (final category in recurrent)
        if (_activePeriod(category.id, source) case final plan? when _activePeriod(category.id, target) == null)
          _period(category.id, target, plan.plannedCents),
    ];
    return runWrite(
      _log,
      'Plan copy $source -> $target (${copies.length})',
      () => _store.database.transaction(() => copies.map(_store.categoryPeriods.save).toList()),
    );
  }

  List<CategoryPeriod> listMonth(BudgetMonth month) =>
      _store.categoryPeriods.query('deleted = 0 AND year = ? AND month = ?', [month.year, month.month]);

  List<CategoryPeriod> listYear(int year) => _store.categoryPeriods.query('deleted = 0 AND year = ?', [year]);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  CategoryPeriod _period(String categoryId, BudgetMonth month, int amountCents) {
    final id = periodId(categoryId, month);
    final existing = _store.categoryPeriods.getById(id);
    return existing == null
        ? CategoryPeriod(
            id: id,
            categoryId: categoryId,
            month: month.month,
            year: month.year,
            plannedCents: amountCents,
          )
        : existing.copyWith(plannedCents: amountCents, deleted: false);
  }

  CategoryPeriod? _activePeriod(String categoryId, BudgetMonth month) {
    final period = _store.categoryPeriods.getById(periodId(categoryId, month));
    return period == null || period.deleted ? null : period;
  }

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);
}
