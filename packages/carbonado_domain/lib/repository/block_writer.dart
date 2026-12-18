import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/repository/block_repository.dart';
import 'package:carbonado_domain/sync/block.dart';
import 'package:carbonado_domain/sync/sync_clock.dart';

// ---------------------------------------------------------------------------
// Block writer: one block per transaction that changes synced rows
// ---------------------------------------------------------------------------

class BlockWriter {
  static const String _pendingTable = 'temp.pending_changes';
  static const String _keySeparator = '|';

  final AppDatabase database;
  String deviceId;
  final SyncClock clock;
  final BlockRepository blocks;
  final ChangeSource author;

  BlockWriter({
    required this.database,
    required this.deviceId,
    required this.clock,
    required this.blocks,
    required this.author,
  }) {
    database.db.execute(
      'CREATE TABLE IF NOT EXISTS $_pendingTable '
      '(seq INTEGER PRIMARY KEY, table_name TEXT NOT NULL, row_id TEXT NOT NULL, column_name TEXT NOT NULL, value)',
    );
    database.beforeCommit = _writeBlock;
  }

  void record({required String table, required String rowId, required Map<String, Object?> fields}) {
    for (final MapEntry(key: column, value: value) in fields.entries) {
      database.db.execute('INSERT INTO $_pendingTable (table_name, row_id, column_name, value) VALUES (?, ?, ?, ?)', [
        table,
        rowId,
        column,
        value,
      ]);
    }
  }

  void _writeBlock() {
    final rows = database.db.select('SELECT table_name, row_id, column_name, value FROM $_pendingTable ORDER BY seq');
    if (rows.isEmpty) return;

    final changes = <String, BlockChange>{};
    for (final row in rows) {
      final change = BlockChange(
        table: row['table_name'] as String,
        rowId: row['row_id'] as String,
        column: row['column_name'] as String,
        value: row['value'],
      );
      changes[[change.table, change.rowId, change.column].join(_keySeparator)] = change;
    }

    final last = blocks.last(deviceId);
    blocks.insert(
      Block.create(
        deviceId: deviceId,
        index: (last?.index ?? 0) + 1,
        parent: last?.hash,
        ts: clock.next(),
        author: author,
        changes: changes.values.toList(),
      ),
      uploaded: false,
    );
    database.db.execute('DELETE FROM $_pendingTable');
  }
}
