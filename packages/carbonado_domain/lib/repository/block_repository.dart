import 'dart:convert';

import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/rebuild_difference.dart';
import 'package:carbonado_domain/dto/row_ref.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';
import 'package:carbonado_domain/sync/block.dart';

// ---------------------------------------------------------------------------
// Block repository
// ---------------------------------------------------------------------------

class BlockRepository {
  final AppDatabase database;
  final Map<String, Map<String, bool>> _required;
  final Map<String, Map<String, Object?>> _defaults;

  BlockRepository({required this.database})
    : _required = _requiredColumns(database),
      _defaults = _defaultValues(database);

  void insert(Block block, {required bool uploaded}) => database.db.execute(
    'INSERT INTO ${Tables.blocks} (device_id, idx, hash, parent, ts, author, uploaded, content) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [
      block.deviceId,
      block.index,
      block.hash,
      block.parent,
      block.ts,
      block.author.name,
      uploaded ? 1 : 0,
      block.content,
    ],
  );

  bool isKnown(Block block) =>
      block.format <= Block.formatVersion &&
      block.changes.every((change) => _required[change.table]?.containsKey(change.column) ?? false);

  // ---------------------------------------------------------------------------
  // Device chains
  // ---------------------------------------------------------------------------

  Block? last(String deviceId) => _blocks('WHERE device_id = ? ORDER BY idx DESC LIMIT 1', [deviceId]).firstOrNull;

  Block? at(String deviceId, int index) => _blocks('WHERE device_id = ? AND idx = ?', [deviceId, index]).firstOrNull;

  List<Block> range(String deviceId, int from, int to) =>
      _blocks('WHERE device_id = ? AND idx BETWEEN ? AND ? ORDER BY idx', [deviceId, from, to]);

  int get count => database.db.select('SELECT COUNT(*) AS blocks FROM ${Tables.blocks}').first['blocks'] as int;

  List<String> deviceIds() => [
    for (final row in database.db.select('SELECT DISTINCT device_id FROM ${Tables.blocks} ORDER BY device_id'))
      row['device_id'] as String,
  ];

  List<Block> waiting(String deviceId) => _blocks('WHERE device_id = ? AND uploaded = 0 ORDER BY idx', [deviceId]);

  int lastUploadedIndex(String deviceId) =>
      database.db.select(
            'SELECT COALESCE(MAX(idx), 0) AS idx FROM ${Tables.blocks} WHERE device_id = ? AND uploaded = 1',
            [deviceId],
          ).first['idx']
          as int;

  void markUploaded(Block block) => database.db.execute(
    'UPDATE ${Tables.blocks} SET uploaded = 1 WHERE device_id = ? AND idx = ?',
    [block.deviceId, block.index],
  );

  void markWaiting(Block block) => database.db.execute(
    'UPDATE ${Tables.blocks} SET uploaded = 0 WHERE device_id = ? AND idx = ?',
    [block.deviceId, block.index],
  );

  void markWaitingAfter(String deviceId, int index) => database.db.execute(
    'UPDATE ${Tables.blocks} SET uploaded = 0 WHERE device_id = ? AND idx > ?',
    [deviceId, index],
  );

  int pendingRows(String deviceId) =>
      database.db.select(
            'SELECT COUNT(DISTINCT (c.value ->> 0) || char(31) || (c.value ->> 1)) AS rows '
            "FROM ${Tables.blocks} b, json_each(b.content, '\$.${Block.changesField}') c "
            'WHERE b.device_id = ? AND b.uploaded = 0',
            [deviceId],
          ).first['rows']
          as int;

  void deleteFrom(String deviceId, int index) =>
      database.db.execute('DELETE FROM ${Tables.blocks} WHERE device_id = ? AND idx >= ?', [deviceId, index]);

  // ---------------------------------------------------------------------------
  // Receive
  // ---------------------------------------------------------------------------

  Set<RowRef> receive(List<Block> blocks) => database.transaction(() {
    final touched = <RowRef>{};
    for (final block in blocks) {
      final saved = database.db.select('SELECT 1 FROM ${Tables.blocks} WHERE device_id = ? AND idx = ?', [
        block.deviceId,
        block.index,
      ]);
      if (saved.isNotEmpty) continue;
      insert(block, uploaded: true);
      touched.addAll([for (final change in block.changes) RowRef(table: change.table, rowId: change.rowId)]);
    }
    _recompute(touched);
    return touched;
  });

  void _recompute(Set<RowRef> rows) {
    if (rows.isEmpty) return;
    final latest = _latest(rows);
    for (final ref in rows) {
      final values = latest[ref];
      if (values != null) _writeRow(ref, values);
    }
  }

  void _writeRow(RowRef ref, Map<String, Object?> values) {
    final existing = database.db.select('SELECT * FROM ${ref.table} WHERE ${SyncedRepository.idColumn} = ?', [
      ref.rowId,
    ]);
    if (existing.isEmpty) {
      if (!_isComplete(ref.table, values)) return;
      final columns = [SyncedRepository.idColumn, ...values.keys];
      database.db.execute(
        'INSERT INTO ${ref.table} (${columns.join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
        [ref.rowId, ...values.values],
      );
      return;
    }
    final changed = {
      for (final entry in values.entries)
        if (existing.first[entry.key] != entry.value) entry.key: entry.value,
    };
    if (changed.isEmpty) return;
    database.db.execute(
      'UPDATE ${ref.table} SET ${changed.keys.map((column) => '$column = ?').join(', ')} '
      'WHERE ${SyncedRepository.idColumn} = ?',
      [...changed.values, ref.rowId],
    );
  }

  // ---------------------------------------------------------------------------
  // Move to a new device
  // ---------------------------------------------------------------------------

  int moveAfter({required String fromDeviceId, required int index, required String toDeviceId}) {
    final moved = _blocks('WHERE device_id = ? AND idx > ? ORDER BY idx', [fromDeviceId, index]);
    database.db.execute('DELETE FROM ${Tables.blocks} WHERE device_id = ? AND idx > ?', [fromDeviceId, index]);
    final touched = <RowRef>{};
    Block? parent;
    for (final block in moved) {
      final copy = Block.create(
        deviceId: toDeviceId,
        index: (parent?.index ?? 0) + 1,
        parent: parent?.hash,
        ts: block.ts,
        author: block.author,
        changes: block.changes,
      );
      insert(copy, uploaded: false);
      touched.addAll([for (final change in block.changes) RowRef(table: change.table, rowId: change.rowId)]);
      parent = copy;
    }
    _recompute(touched);
    return moved.length;
  }

  // ---------------------------------------------------------------------------
  // Rebuild
  // ---------------------------------------------------------------------------

  List<RebuildDifference> rebuildDifferences() {
    final rebuilt = _rebuiltRows();
    final differences = <RebuildDifference>[];
    for (final table in Tables.synced) {
      final current = {
        for (final row in database.db.select('SELECT * FROM $table')) row[SyncedRepository.idColumn] as String: row,
      };
      final ids = {
        ...current.keys,
        for (final ref in rebuilt.keys)
          if (ref.table == table) ref.rowId,
      }.toList()..sort();
      for (final rowId in ids) {
        final now = current[rowId];
        final next = rebuilt[RowRef(table: table, rowId: rowId)];
        for (final column in _required[table]!.keys) {
          if (now?[column] == next?[column]) continue;
          differences.add(
            RebuildDifference(
              table: table,
              rowId: rowId,
              column: column,
              current: now?[column]?.toString(),
              rebuilt: next?[column]?.toString(),
            ),
          );
        }
      }
    }
    return differences;
  }

  int rebuild() => database.transaction(() {
    final rebuilt = _rebuiltRows();
    for (final table in Tables.synced) {
      database.db.execute('DELETE FROM $table');
    }
    for (final MapEntry(key: ref, value: values) in rebuilt.entries) {
      final columns = [SyncedRepository.idColumn, ...values.keys];
      database.db.execute(
        'INSERT INTO ${ref.table} (${columns.join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
        [ref.rowId, ...values.values],
      );
    }
    return rebuilt.length;
  });

  Map<RowRef, Map<String, Object?>> _rebuiltRows() => {
    for (final MapEntry(key: ref, value: values) in _latest(null).entries)
      if (_isComplete(ref.table, values)) ref: {..._defaults[ref.table]!, ...values},
  };

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Map<RowRef, Map<String, Object?>> _latest(Set<RowRef>? rows) {
    final latest = <RowRef, Map<String, Object?>>{};
    for (final row in database.db.select(
      'SELECT table_name, row_id, column_name, value FROM ('
      'SELECT c.value ->> 0 AS table_name, c.value ->> 1 AS row_id, c.value ->> 2 AS column_name, '
      'c.value ->> 3 AS value, ROW_NUMBER() OVER (PARTITION BY c.value ->> 0, c.value ->> 1, c.value ->> 2 '
      'ORDER BY b.ts DESC, b.device_id DESC) AS rank '
      "FROM ${Tables.blocks} b, json_each(b.content, '\$.${Block.changesField}') c "
      '${rows == null ? '' : 'WHERE c.value ->> 1 IN (SELECT value FROM json_each(?))'}'
      ') WHERE rank = 1',
      [
        if (rows != null) jsonEncode([for (final row in rows) row.rowId]),
      ],
    )) {
      final ref = RowRef(table: row['table_name'] as String, rowId: row['row_id'] as String);
      (latest[ref] ??= {})[row['column_name'] as String] = row['value'];
    }
    return latest;
  }

  bool _isComplete(String table, Map<String, Object?> values) =>
      _required[table]?.entries.every((column) => !column.value || values.containsKey(column.key)) ?? false;

  List<Block> _blocks(String where, List<Object?> parameters) => [
    for (final row in database.db.select('SELECT content FROM ${Tables.blocks} $where', parameters))
      ?Block.tryParse(row['content'] as String),
  ];

  static Map<String, Map<String, bool>> _requiredColumns(AppDatabase database) => {
    for (final table in Tables.synced)
      table: {
        for (final row in database.db.select('PRAGMA table_info($table)'))
          if (row['name'] != SyncedRepository.idColumn)
            row['name'] as String: row['notnull'] == 1 && row['dflt_value'] == null,
      },
  };

  static Map<String, Map<String, Object?>> _defaultValues(AppDatabase database) => {
    for (final table in Tables.synced)
      table: {
        for (final row in database.db.select('PRAGMA table_info($table)'))
          if (row['dflt_value'] case final String value)
            row['name'] as String: database.db.select('SELECT $value AS value').first['value'],
      },
  };
}
