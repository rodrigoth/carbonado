import 'package:carbonado_domain/core/change_source.dart';

// ---------------------------------------------------------------------------
// One field change of one block in the history
// ---------------------------------------------------------------------------

class ChangeEntry {
  final int changedMs;
  final ChangeSource source;
  final String deviceId;
  final int blockIndex;
  final String table;
  final String rowId;
  final bool isInsert;
  final String column;
  final String? oldValue;
  final String? newValue;

  const ChangeEntry({
    required this.changedMs,
    required this.source,
    required this.deviceId,
    required this.blockIndex,
    required this.table,
    required this.rowId,
    required this.isInsert,
    required this.column,
    required this.oldValue,
    required this.newValue,
  });
}
