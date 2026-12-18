// ---------------------------------------------------------------------------
// CSV record
// ---------------------------------------------------------------------------

class CsvRecord {
  final int lineNumber;
  final List<String> cells;

  const CsvRecord({required this.lineNumber, required this.cells});

  bool get isBlank => cells.every((cell) => cell.trim().isEmpty);
}

// ---------------------------------------------------------------------------
// CSV reader
// ---------------------------------------------------------------------------

class Csv {
  static const String _quote = '"';
  static const String _lineFeed = '\n';
  static const String _carriageReturn = '\r';
  static const String _byteOrderMark = '﻿';

  static List<CsvRecord> parse(String text, String delimiter) {
    final source = text.startsWith(_byteOrderMark) ? text.substring(_byteOrderMark.length) : text;
    final records = <CsvRecord>[];
    final cell = StringBuffer();
    var cells = <String>[];
    var inQuotes = false;
    var line = 1;
    var recordLine = line;

    void endRecord() {
      cells.add(cell.toString());
      cell.clear();
      records.add(CsvRecord(lineNumber: recordLine, cells: cells));
      cells = <String>[];
    }

    for (var index = 0; index < source.length; index++) {
      final char = source[index];
      if (inQuotes) {
        if (char != _quote) {
          if (char == _lineFeed) line++;
          cell.write(char);
        } else if (index + 1 < source.length && source[index + 1] == _quote) {
          cell.write(_quote);
          index++;
        } else {
          inQuotes = false;
        }
      } else if (char == _quote) {
        inQuotes = true;
      } else if (char == delimiter) {
        cells.add(cell.toString());
        cell.clear();
      } else if (char == _lineFeed) {
        endRecord();
        line++;
        recordLine = line;
      } else if (char != _carriageReturn) {
        cell.write(char);
      }
    }
    if (cell.isNotEmpty || cells.isNotEmpty) {
      endRecord();
    }
    return records;
  }
}
