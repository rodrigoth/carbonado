// ---------------------------------------------------------------------------
// One row of a synced table
// ---------------------------------------------------------------------------

class RowRef {
  final String table;
  final String rowId;

  const RowRef({required this.table, required this.rowId});

  @override
  bool operator ==(Object other) => other is RowRef && other.table == table && other.rowId == rowId;

  @override
  int get hashCode => Object.hash(table, rowId);
}
