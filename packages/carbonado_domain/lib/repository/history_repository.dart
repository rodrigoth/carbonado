import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/change_entry.dart';
import 'package:carbonado_domain/sync/block.dart';

// ---------------------------------------------------------------------------
// History repository: field changes read from the blocks
// ---------------------------------------------------------------------------

class HistoryRepository {
  static const String _historyQuery =
      'WITH changes AS (SELECT b.device_id, b.idx, b.ts, b.author, c.key AS pos, '
      'c.value ->> 0 AS table_name, c.value ->> 1 AS row_id, c.value ->> 2 AS column_name, c.value ->> 3 AS value '
      "FROM ${Tables.blocks} b, json_each(b.content, '\$.${Block.changesField}') c), "
      'history AS (SELECT *, '
      'LAG(value) OVER (PARTITION BY table_name, row_id, column_name ORDER BY ts, device_id) AS old_value, '
      "FIRST_VALUE(device_id || ':' || idx) OVER (PARTITION BY table_name, row_id ORDER BY ts, device_id) "
      "= device_id || ':' || idx AS is_insert "
      'FROM changes), '
      'shown AS (SELECT * FROM history WHERE (is_insert OR old_value IS NOT value)';
  static const String _saveColumns = 'device_id, idx, table_name, row_id';

  final AppDatabase database;

  const HistoryRepository({required this.database});

  List<ChangeEntry> query({
    ChangeSource? source,
    String? table,
    String? rowId,
    String? deviceId,
    int? afterIndex,
    int? limit,
  }) {
    final conditions = [
      if (source != null) 'author = ?',
      if (table != null) 'table_name = ?',
      if (rowId != null) 'row_id = ?',
      if (deviceId != null) 'device_id = ?',
      if (afterIndex != null) 'idx > ?',
    ];
    final saves = limit == null
        ? ''
        : 'WHERE ($_saveColumns) IN (SELECT $_saveColumns FROM shown GROUP BY $_saveColumns '
              'ORDER BY MAX(ts) DESC, device_id DESC LIMIT ?) ';
    final order = rowId == null
        ? 'ts DESC, device_id DESC, idx DESC, table_name, row_id, pos'
        : 'ts, device_id, idx, table_name, pos';
    final rows = database.db.select(
      '$_historyQuery${conditions.map((condition) => ' AND $condition').join()}) '
      'SELECT * FROM shown $saves ORDER BY $order',
      [?source?.name, ?table, ?rowId, ?deviceId, ?afterIndex, ?limit],
    );
    return [for (final row in rows) _entry(row)];
  }

  List<String> rowIdsStartingWith(String prefix) => [
    for (final row in database.db.select(
      "SELECT DISTINCT c.value ->> 1 AS row_id FROM ${Tables.blocks} b, json_each(b.content, '\$.${Block.changesField}') c "
      'WHERE substr(c.value ->> 1, 1, length(?)) = ?',
      [prefix, prefix],
    ))
      row['row_id'] as String,
  ];

  static ChangeEntry _entry(Map<String, dynamic> row) => ChangeEntry(
    changedMs: row['ts'] as int,
    source: ChangeSource.values.byName(row['author'] as String),
    deviceId: row['device_id'] as String,
    blockIndex: row['idx'] as int,
    table: row['table_name'] as String,
    rowId: row['row_id'] as String,
    isInsert: row['is_insert'] == 1,
    column: row['column_name'] as String,
    oldValue: row['old_value']?.toString(),
    newValue: row['value']?.toString(),
  );
}
