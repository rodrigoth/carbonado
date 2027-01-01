import 'package:sqlite3/sqlite3.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';

// ---------------------------------------------------------------------------
// Staged transactions (local to this device)
// ---------------------------------------------------------------------------

class StagedTransactionRepository {
  static const String _order = 'ORDER BY date_occurred, line_index';

  final AppDatabase database;

  const StagedTransactionRepository({required this.database});

  List<StagedTransaction> startingWith(String prefix) => [
    for (final row in database.db.select(
      'SELECT * FROM ${Tables.stagedTransactions} WHERE substr(id, 1, length(?)) = ?',
      [prefix, prefix],
    ))
      _fromRow(row),
  ];

  List<StagedTransaction> list({String? accountId}) => [
    for (final row in database.db.select(
      'SELECT * FROM ${Tables.stagedTransactions} WHERE (? IS NULL OR account_id = ?) $_order',
      [accountId, accountId],
    ))
      _fromRow(row),
  ];

  int count() => database.db.select('SELECT COUNT(*) AS count FROM ${Tables.stagedTransactions}').first['count'] as int;

  bool hasFingerprint(String fingerprint) => database.db.select(
    'SELECT 1 FROM ${Tables.stagedTransactions} WHERE fingerprint = ? LIMIT 1',
    [fingerprint],
  ).isNotEmpty;

  void insert(StagedTransaction row) {
    database.db.execute(
      'INSERT INTO ${Tables.stagedTransactions} (id, account_id, fingerprint, line_index, date_occurred, '
      'payee, amount_cents, notes) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [row.id, row.accountId, row.fingerprint, row.lineIndex, row.dateMs, row.payee, row.amountCents, row.notes],
    );
  }

  void refresh(ImportRow row) {
    database.db.execute(
      'UPDATE ${Tables.stagedTransactions} SET line_index = ?, date_occurred = ?, payee = ?, amount_cents = ?, notes = ? '
      'WHERE fingerprint = ?',
      [row.lineIndex, row.dateMs, row.payee, row.amountCents, row.notes, row.fingerprint],
    );
  }

  int deleteAll({String? accountId}) {
    database.db.execute('DELETE FROM ${Tables.stagedTransactions} WHERE (? IS NULL OR account_id = ?)', [
      accountId,
      accountId,
    ]);
    return database.db.updatedRows;
  }

  void deleteWithoutAccount() => database.db.execute(
    'DELETE FROM ${Tables.stagedTransactions} WHERE account_id NOT IN (SELECT id FROM ${Tables.accounts})',
  );

  void delete(String id) {
    database.db.execute('DELETE FROM ${Tables.stagedTransactions} WHERE id = ?', [id]);
  }

  StagedTransaction _fromRow(Row row) => StagedTransaction(
    id: row['id'] as String,
    accountId: row['account_id'] as String,
    fingerprint: row['fingerprint'] as String,
    lineIndex: row['line_index'] as int,
    dateMs: row['date_occurred'] as int,
    payee: row['payee'] as String,
    amountCents: row['amount_cents'] as int,
    notes: row['notes'] as String,
  );
}
