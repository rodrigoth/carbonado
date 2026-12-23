import 'package:sqlite3/sqlite3.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/repository/block_writer.dart';

// ---------------------------------------------------------------------------
// Synced repository
// ---------------------------------------------------------------------------

class SyncedRepository<T> {
  static const String idColumn = 'id';
  static const String deletedColumn = 'deleted';
  static const int deletedTrue = 1;
  static const int deletedFalse = 0;

  final AppDatabase database;
  final BlockWriter blockWriter;
  final String table;
  final T Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(T entity) toJson;

  SyncedRepository({
    required this.database,
    required this.blockWriter,
    required this.table,
    required this.fromJson,
    required this.toJson,
  });

  T? getById(String id) {
    final row = _selectRow(id);
    return row == null ? null : fromJson(row);
  }

  List<T> getAll() => query('$deletedColumn = ?', [deletedFalse]);

  List<T> query(String where, List<Object?> parameters) =>
      database.db.select('SELECT * FROM $table WHERE $where', parameters).map(fromJson).toList();

  T save(T entity) {
    final values = toJson(entity);
    return database.transaction(() => _write(values[idColumn] as String, values));
  }

  T saveWhole(T entity) {
    final values = toJson(entity);
    final id = values[idColumn] as String;
    return database.transaction(() {
      final saved = _write(id, values);
      blockWriter.record(table: table, rowId: id, fields: Map.of(values)..remove(idColumn));
      return saved;
    });
  }

  bool softDelete(String id) => database.transaction(() {
    if (_selectRow(id) == null) {
      return false;
    }
    _write(id, {deletedColumn: deletedTrue});
    return true;
  });

  // ---------------------------------------------------------------------------
  // Write path
  // ---------------------------------------------------------------------------

  T _write(String id, Map<String, dynamic> values) {
    final existing = _selectRow(id);
    if (existing == null) {
      return _insert(id, values);
    }

    final changed = {
      for (final entry in values.entries)
        if (entry.key != idColumn && existing[entry.key] != entry.value) entry.key: entry.value,
    };
    if (changed.isEmpty) {
      return fromJson(existing);
    }

    database.db.execute(
      'UPDATE $table SET ${changed.keys.map((column) => '$column = ?').join(', ')} WHERE $idColumn = ?',
      [...changed.values, id],
    );
    blockWriter.record(table: table, rowId: id, fields: changed);
    return getById(id) as T;
  }

  T _insert(String id, Map<String, dynamic> values) {
    final fields = Map<String, dynamic>.of(values)..remove(idColumn);
    final columns = [idColumn, ...fields.keys];

    database.db.execute(
      'INSERT INTO $table (${columns.join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
      [id, ...fields.values],
    );
    blockWriter.record(table: table, rowId: id, fields: fields);
    return getById(id) as T;
  }

  // ---------------------------------------------------------------------------
  // Row helpers
  // ---------------------------------------------------------------------------

  Row? _selectRow(String id) {
    final rows = database.db.select('SELECT * FROM $table WHERE $idColumn = ?', [id]);
    return rows.isEmpty ? null : rows.first;
  }
}
