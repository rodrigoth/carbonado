// ---------------------------------------------------------------------------
// Command output
// ---------------------------------------------------------------------------

sealed class CommandOutput {
  const CommandOutput();
}

final class MessageOutput extends CommandOutput {
  final String text;

  const MessageOutput(this.text);
}

final class FieldsOutput extends CommandOutput {
  final List<CommandField> fields;

  FieldsOutput(List<CommandField> fields) : fields = List.unmodifiable(fields);
}

final class CommandField {
  final String label;
  final String value;

  const CommandField({required this.label, required this.value});
}

final class TableOutput extends CommandOutput {
  final List<String> columns;
  final List<CommandTableRow> rows;
  final String? note;

  TableOutput({required List<String> columns, required List<CommandTableRow> rows, this.note})
    : columns = List.unmodifiable(columns),
      rows = List.unmodifiable(rows);
}

final class CommandTableRow {
  final List<String> cells;

  CommandTableRow(List<String> cells) : cells = List.unmodifiable(cells);
}
