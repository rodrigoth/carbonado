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
    final isCategory = category != null && !category.deleted;
    if (!isCategory && !_isSavingAccount(categoryId)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: PlanStrings.lineNotFound,
        detail: 'Plan rejected: $categoryId is no active category or off-budget account',
      );
    }
    if (category?.isSystem ?? false) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: PlanStrings.systemEnvelope,
        detail: 'Plan rejected: system category $categoryId',
      );
    }
    if (category?.archived ?? false) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: CategoryStrings.archived,
        detail: 'Plan rejected: archived category $categoryId',
      );
    }
    if (!isCategory && _store.accounts.getById(categoryId)!.archived) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: AccountStrings.archived,
        detail: 'Plan rejected: archived account $categoryId',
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

    final recurrentIds = [
      for (final category in _store.categories.getAll())
        if (category.isRecurrent && !category.isSystem && !category.archived) category.id,
      for (final account in _store.accounts.getAll())
        if (!account.onBudget && account.showInBudget && !account.archived) account.id,
    ];
    final copies = [
      for (final id in recurrentIds)
        if (_activePeriod(id, source) case final plan? when _activePeriod(id, target) == null)
          _period(id, target, plan.plannedCents),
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

  bool _isSavingAccount(String id) {
    final account = _store.accounts.getById(id);
    return account != null && !account.deleted && !account.onBudget && account.showInBudget;
  }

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
