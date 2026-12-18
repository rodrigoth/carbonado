// ---------------------------------------------------------------------------
// One field that a rebuild from the blocks would change
// ---------------------------------------------------------------------------

class RebuildDifference {
  final String table;
  final String rowId;
  final String column;
  final String? current;
  final String? rebuilt;

  const RebuildDifference({
    required this.table,
    required this.rowId,
    required this.column,
    required this.current,
    required this.rebuilt,
  });
}
