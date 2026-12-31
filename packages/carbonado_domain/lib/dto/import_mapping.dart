import 'package:carbonado_domain/dto/import_profile.dart';

// ---------------------------------------------------------------------------
// Column mapping guessed from a file
// ---------------------------------------------------------------------------

class ImportMapping {
  final String delimiter;
  final ImportEncoding encoding;
  final int skipLines;
  final int? dateColumn;
  final List<String> dateFormats;
  final String? ambiguousDate;
  final List<String> dateChoices;
  final String? dateExample;
  final int? amountColumn;
  final int? moneyOutColumn;
  final int? moneyInColumn;
  final String? decimalSeparator;
  final bool invertSign;
  final int? payeeColumn;
  final int? notesColumn;

  const ImportMapping({
    required this.delimiter,
    required this.encoding,
    required this.skipLines,
    required this.dateColumn,
    required this.dateFormats,
    required this.ambiguousDate,
    required this.dateChoices,
    required this.dateExample,
    required this.amountColumn,
    required this.moneyOutColumn,
    required this.moneyInColumn,
    required this.decimalSeparator,
    required this.invertSign,
    required this.payeeColumn,
    required this.notesColumn,
  });
}

// ---------------------------------------------------------------------------
// One of the first lines of a file
// ---------------------------------------------------------------------------

class ImportSampleLine {
  final int index;
  final int lineNumber;
  final List<String> cells;

  const ImportSampleLine({required this.index, required this.lineNumber, required this.cells});
}
