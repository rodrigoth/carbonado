// ---------------------------------------------------------------------------
// File encoding of an import
// ---------------------------------------------------------------------------

enum ImportEncoding { utf8, latin1 }

// ---------------------------------------------------------------------------
// Encoding and delimiter guessed from a file
// ---------------------------------------------------------------------------

class ImportFileFormat {
  final String delimiter;
  final ImportEncoding encoding;

  const ImportFileFormat({required this.delimiter, required this.encoding});
}

// ---------------------------------------------------------------------------
// How the CSV files of one account are read
// ---------------------------------------------------------------------------

class ImportProfile {
  static const String commaSeparator = ',';
  static const String dotSeparator = '.';
  static const List<String> decimalSeparators = [commaSeparator, dotSeparator];

  final String accountId;
  final String delimiter;
  final ImportEncoding encoding;
  final int skipLines;
  final int dateColumn;
  final String dateFormat;
  final int? amountColumn;
  final int? moneyOutColumn;
  final int? moneyInColumn;
  final String decimalSeparator;
  final bool invertSign;
  final List<int> payeeColumns;
  final List<int> notesColumns;

  const ImportProfile({
    required this.accountId,
    required this.delimiter,
    required this.encoding,
    required this.skipLines,
    required this.dateColumn,
    required this.dateFormat,
    this.amountColumn,
    this.moneyOutColumn,
    this.moneyInColumn,
    required this.decimalSeparator,
    required this.invertSign,
    required this.payeeColumns,
    required this.notesColumns,
  });
}
