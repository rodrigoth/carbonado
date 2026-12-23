import 'dart:convert';

import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/account_amount.dart';
import 'package:carbonado_domain/dto/account_month_amount.dart';
import 'package:carbonado_domain/dto/account_usage.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/category_amount.dart';
import 'package:carbonado_domain/dto/category_month_amount.dart';
import 'package:carbonado_domain/dto/category_usage.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';
import 'package:carbonado_domain/sync/block.dart';

// ---------------------------------------------------------------------------
// Transaction repository
// ---------------------------------------------------------------------------

class TransactionRepository extends SyncedRepository<Transaction> {
  static const String _budgetedRows =
      'FROM ${Tables.transactions} t JOIN ${Tables.accounts} a ON a.id = t.account_id '
      'WHERE t.deleted = 0 AND a.on_budget = 1 AND t.category_id IS NOT NULL';
  static const String _savedRows =
      'FROM ${Tables.transactions} t JOIN ${Tables.accounts} a ON a.id = t.account_id '
      'JOIN ${Tables.accounts} s ON s.id = t.transfer_account_id '
      'WHERE t.deleted = 0 AND a.on_budget = 1 AND s.on_budget = 0 AND t.category_id IS NULL';
  static const String _budgetSortKey = 't.budget_year * ${BudgetMonth.monthsInYear} + t.budget_month';

  TransactionRepository({required super.database, required super.blockWriter})
    : super(table: Tables.transactions, fromJson: Transaction.fromJson, toJson: _toJson);

  List<CategoryAmount> sumByCategory(BudgetMonth month, {List<String> exceptTransfersWith = const []}) => database.db
      .select(
        'SELECT t.category_id AS category_id, SUM(t.amount_cents) AS total $_budgetedRows '
        'AND t.budget_year = ? AND t.budget_month = ? '
        "AND COALESCE(t.transfer_account_id, '') NOT IN (SELECT value FROM json_each(?)) GROUP BY t.category_id",
        [month.year, month.month, jsonEncode(exceptTransfersWith)],
      )
      .map((row) => CategoryAmount(categoryId: row['category_id'] as String, amountCents: row['total'] as int))
      .toList();

  List<CategoryMonthAmount> sumByCategoryAndMonth(int year) => database.db
      .select(
        'SELECT t.category_id AS category_id, t.budget_month AS month, SUM(t.amount_cents) AS total $_budgetedRows '
        'AND t.budget_year = ? GROUP BY t.category_id, t.budget_month',
        [year],
      )
      .map(
        (row) => CategoryMonthAmount(
          categoryId: row['category_id'] as String,
          month: row['month'] as int,
          amountCents: row['total'] as int,
        ),
      )
      .toList();

  List<AccountAmount> sumBySavingAccount(BudgetMonth month) => database.db
      .select(
        'SELECT t.transfer_account_id AS account_id, SUM(t.amount_cents) AS total $_savedRows '
        'AND t.budget_year = ? AND t.budget_month = ? GROUP BY t.transfer_account_id',
        [month.year, month.month],
      )
      .map((row) => AccountAmount(accountId: row['account_id'] as String, amountCents: row['total'] as int))
      .toList();

  List<AccountMonthAmount> sumBySavingAccountAndMonth(int year) => database.db
      .select(
        'SELECT t.transfer_account_id AS account_id, t.budget_month AS month, SUM(t.amount_cents) AS total '
        '$_savedRows AND t.budget_year = ? GROUP BY t.transfer_account_id, t.budget_month',
        [year],
      )
      .map(
        (row) => AccountMonthAmount(
          accountId: row['account_id'] as String,
          month: row['month'] as int,
          amountCents: row['total'] as int,
        ),
      )
      .toList();

  List<int> budgetYears() => database.db
      .select('SELECT DISTINCT t.budget_year AS year $_budgetedRows')
      .map((row) => row['year'] as int)
      .toList();

  List<CategoryUsage> usageByCategory({required BudgetMonth from, required BudgetMonth to, required BudgetMonth upTo}) =>
      database.db
          .select(
            'SELECT t.category_id AS category_id, COUNT(*) AS count, MIN($_budgetSortKey) AS first_key, '
            'MAX(t.date_occurred) AS last_used, '
            'SUM(CASE WHEN $_budgetSortKey BETWEEN ? AND ? THEN t.amount_cents ELSE 0 END) AS range_total, '
            'SUM(CASE WHEN t.budget_year = ? AND $_budgetSortKey <= ? THEN t.amount_cents ELSE 0 END) AS year_total '
            '$_budgetedRows GROUP BY t.category_id',
            [from.sortKey, to.sortKey, upTo.year, upTo.sortKey],
          )
          .map(
            (row) => CategoryUsage(
              categoryId: row['category_id'] as String,
              transactionCount: row['count'] as int,
              firstMonthKey: row['first_key'] as int,
              lastUsedMs: row['last_used'] as int,
              rangeCents: row['range_total'] as int,
              yearCents: row['year_total'] as int,
            ),
          )
          .toList();

  List<AccountUsage> usageByAccount() => database.db
      .select(
        'SELECT account_id, COUNT(*) AS count, MAX(date_occurred) AS last_used, '
        'MAX(CASE WHEN import_fingerprint IS NOT NULL THEN date_occurred END) AS last_imported, '
        'SUM(CASE WHEN is_reconciled = 0 THEN 1 ELSE 0 END) AS unreconciled, SUM(amount_cents) AS total '
        'FROM ${Tables.transactions} WHERE deleted = 0 GROUP BY account_id',
      )
      .map(
        (row) => AccountUsage(
          accountId: row['account_id'] as String,
          transactionCount: row['count'] as int,
          lastUsedMs: row['last_used'] as int,
          lastImportedMs: row['last_imported'] as int?,
          unreconciledCount: row['unreconciled'] as int,
          totalCents: row['total'] as int,
        ),
      )
      .toList();

  int sumBefore(BudgetMonth month) => _sumBefore(_budgetedRows, month) + _sumBefore(_savedRows, month);

  int sumByAccount(String accountId) {
    final row = database.db
        .select('SELECT SUM(amount_cents) AS total FROM ${Tables.transactions} WHERE deleted = 0 AND account_id = ?', [
          accountId,
        ])
        .first;
    return row['total'] as int? ?? 0;
  }

  List<AccountAmount> sumByAccountBefore(int dateMs) => database.db
      .select(
        'SELECT account_id, SUM(amount_cents) AS total FROM ${Tables.transactions} '
        'WHERE deleted = 0 AND date_occurred < ? GROUP BY account_id',
        [dateMs],
      )
      .map((row) => AccountAmount(accountId: row['account_id'] as String, amountCents: row['total'] as int))
      .toList();

  List<AccountMonthAmount> sumByAccountAndMonth(int year) => database.db
      .select(
        "SELECT account_id, CAST(strftime('%m', date_occurred / 1000, 'unixepoch') AS INTEGER) AS month, "
        'SUM(amount_cents) AS total FROM ${Tables.transactions} '
        'WHERE deleted = 0 AND date_occurred >= ? AND date_occurred < ? GROUP BY account_id, month',
        [DateTime.utc(year).millisecondsSinceEpoch, DateTime.utc(year + 1).millisecondsSinceEpoch],
      )
      .map(
        (row) => AccountMonthAmount(
          accountId: row['account_id'] as String,
          month: row['month'] as int,
          amountCents: row['total'] as int,
        ),
      )
      .toList();

  int sumThrough(String accountId, int dateMs) {
    final row = database.db
        .select(
          'SELECT SUM(amount_cents) AS total FROM ${Tables.transactions} '
          'WHERE deleted = 0 AND account_id = ? AND date_occurred <= ?',
          [accountId, dateMs],
        )
        .first;
    return row['total'] as int? ?? 0;
  }

  int sumDeposits(String accountId, {required int fromMs, required int toMs, required List<String> exceptFrom}) {
    final row = database.db
        .select(
          'SELECT SUM(amount_cents) AS total FROM ${Tables.transactions} '
          'WHERE deleted = 0 AND account_id = ? AND amount_cents > 0 AND transfer_account_id IS NOT NULL '
          'AND date_occurred BETWEEN ? AND ? AND transfer_account_id NOT IN (SELECT value FROM json_each(?))',
          [accountId, fromMs, toMs, jsonEncode(exceptFrom)],
        )
        .first;
    return row['total'] as int? ?? 0;
  }

  Map<String, Transaction> whenReconciled(List<String> ids) {
    final fields = <String, Map<String, dynamic>>{};
    for (final row in database.db.select(
      'WITH changes AS (SELECT b.device_id, b.idx, b.ts, c.value ->> 1 AS row_id, c.value ->> 2 AS name, '
      "c.value ->> 3 AS value FROM ${Tables.blocks} b, json_each(b.content, '\$.${Block.changesField}') c "
      "WHERE c.value ->> 0 = '${Tables.transactions}' AND c.value ->> 1 IN (SELECT value FROM json_each(?))), "
      'locks AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY row_id ORDER BY ts DESC, device_id DESC) AS rank '
      "FROM changes WHERE name = 'is_reconciled' AND value = 1) "
      'SELECT c.row_id, c.name, c.value FROM changes c '
      'JOIN locks l ON l.rank = 1 AND l.row_id = c.row_id AND l.device_id = c.device_id AND l.idx = c.idx',
      [jsonEncode(ids)],
    )) {
      final id = row['row_id'] as String;
      (fields[id] ??= {SyncedRepository.idColumn: id})[row['name'] as String] = row['value'];
    }
    return {
      for (final entry in fields.entries)
        if (entry.value.containsKey('amount_cents')) entry.key: Transaction.fromJson(entry.value),
    };
  }

  Transaction? byFingerprint(String fingerprint) {
    final matches = query('deleted = 0 AND import_fingerprint = ? LIMIT 1', [fingerprint]);
    return matches.isEmpty ? null : matches.first;
  }

  Transaction? closest({
    required String accountId,
    required int amountCents,
    required int dateMs,
    required int windowMs,
  }) {
    final matches = query(
      'deleted = 0 AND is_system = 0 AND account_id = ? AND amount_cents = ? '
      'AND date_occurred BETWEEN ? AND ? ORDER BY ABS(date_occurred - ?) LIMIT 1',
      [accountId, amountCents, dateMs - windowMs, dateMs + windowMs, dateMs],
    );
    return matches.isEmpty ? null : matches.first;
  }

  int _sumBefore(String rows, BudgetMonth month) {
    final row = database.db
        .select('SELECT SUM(t.amount_cents) AS total $rows AND $_budgetSortKey < ?', [month.sortKey])
        .first;
    return row['total'] as int? ?? 0;
  }

  static Map<String, dynamic> _toJson(Transaction transaction) => transaction.toJson();
}
