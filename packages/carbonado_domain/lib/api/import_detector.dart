import 'dart:math';

import 'package:carbonado_domain/dto/import_mapping.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/util/csv.dart';
import 'package:carbonado_domain/util/date_pattern.dart';

// ---------------------------------------------------------------------------
// Column mapping guessed from the lines of a file
// ---------------------------------------------------------------------------

class ImportDetector {
  static const int _lineLimit = 100;
  static const int _decimalScore = _lineLimit + 1;
  static const int _signedScore = _decimalScore;
  static const int _signedDecimalScore = _signedScore + _lineLimit;
  static const int _defaultSkipLines = 1;
  static const String _minus = '-';
  static const List<String> _compactFormats = ['yyyyMMdd', 'ddMMyyyy', 'MMddyyyy'];
  static final RegExp _yearFirstDate = RegExp(r'^\d{4}([/.\- ])\d{1,2}\1\d{1,2}(?!\d)');
  static final RegExp _longYearDate = RegExp(r'^\d{1,2}([/.\- ])\d{1,2}\1\d{4}(?!\d)');
  static final RegExp _shortYearDate = RegExp(r'^\d{1,2}([/.\- ])\d{1,2}\1\d{2}(?!\d)');
  static final RegExp _shortYearFirstFormat = RegExp(r'^yy(?!yy)');
  static final RegExp _compactDate = RegExp(r'^\d{8}(?!\d)');
  static final RegExp _spaces = RegExp(r'\s');
  static final RegExp _amount = RegExp(
    r"^[-+]?[A-Za-z]{0,3}\p{Sc}?[-+]?(?:\d{1,3}(?:([.,'])\d{3})+|\d+)(?:([.,])\d{1,2})?[-+]?(?:\p{Sc}|[A-Za-z]{1,3})?$",
    unicode: true,
  );
  static final RegExp _word = RegExp(r'(?:^|\s)[^\s\d]*\p{L}{3}[^\s\d]*(?=\s|$)', unicode: true);

  final List<CsvRecord> _records;
  final int _columnCount;

  ImportDetector._(this._records) : _columnCount = _records.fold(0, (count, record) => max(count, record.cells.length));

  factory ImportDetector(List<CsvRecord> records) => ImportDetector._(records.take(_lineLimit).toList());

  ImportMapping detect(ImportFileFormat format, {int? dateColumn, int? amountColumn}) {
    final date = dateColumn ?? _dateColumn();
    final dateVotes = date == null ? const <String, int>{} : _dateVotes(date);
    final dateFormats = _bestFormats(dateVotes);
    final dateExample = date == null ? null : _dateExample(date, dateVotes.keys);
    final money = amountColumn == null && date != null ? _moneyColumns(date) : null;
    final amount = money == null ? amountColumn ?? _amountColumn(date) : null;
    final amounts = [?amount, ?money?.moneyOut, ?money?.moneyIn];
    final firstRow = date == null ? -1 : _records.indexWhere((record) => _hasDate(record, date));
    final rows = [
      for (final record in _records)
        if (_isTransaction(record, date, amounts)) record,
    ];
    final texts = _textColumns(rows, {date, ...amounts});

    return ImportMapping(
      delimiter: format.delimiter,
      encoding: format.encoding,
      skipLines: firstRow < 0 ? _defaultSkipLines : firstRow,
      dateColumn: date,
      dateFormats: dateFormats,
      ambiguousDate: date == null ? null : _ambiguousDate(date, dateFormats),
      dateChoices: dateExample == null ? const [] : _readings(dateExample, dateVotes.keys).values.toList(),
      dateExample: dateExample,
      amountColumn: amount,
      moneyOutColumn: money?.moneyOut,
      moneyInColumn: money?.moneyIn,
      decimalSeparator: _decimalSeparator(amounts),
      invertSign: amount != null && rows.isNotEmpty && !_hasMinus(rows, amount),
      payeeColumn: texts.firstOrNull,
      notesColumn: texts.elementAtOrNull(1),
    );
  }

  // ---------------------------------------------------------------------------
  // Date
  // ---------------------------------------------------------------------------

  int? _dateColumn() =>
      _bestColumn((column) => _records.where((record) => _readableFormats(_cell(record, column)).isNotEmpty).length);

  Map<String, int> _dateVotes(int column) {
    final votes = <String, int>{};
    for (final record in _records) {
      for (final format in _readableFormats(_cell(record, column))) {
        votes[format] = (votes[format] ?? 0) + 1;
      }
    }
    return votes;
  }

  static List<String> _bestFormats(Map<String, int> votes) {
    final most = votes.values.fold(0, max);
    final best = [
      for (final MapEntry(key: format, value: count) in votes.entries)
        if (count == most) format,
    ];
    final usual = best.where((format) => !_isShortYearFirst(format)).toList();

    return usual.isEmpty ? best : usual;
  }

  static bool _isShortYearFirst(String format) => _shortYearFirstFormat.hasMatch(format);

  String? _ambiguousDate(int column, List<String> formats) {
    final example = _dateExample(column, formats);

    return example != null && _readings(example, formats).length > 1 ? example : null;
  }

  String? _dateExample(int column, Iterable<String> formats) {
    String? example;
    var mostReadings = 0;
    for (final record in _records) {
      final cell = _cell(record, column);
      final count = _readings(cell, formats).length;
      if (count > mostReadings) {
        example = cell;
        mostReadings = count;
      }
    }
    return example;
  }

  static Map<int, String> _readings(String cell, Iterable<String> formats) {
    final readings = <int, String>{};
    for (final format in formats) {
      final dateMs = DatePattern.tryParse(format)!.parseToMs(cell);
      if (dateMs != null) {
        readings.putIfAbsent(dateMs, () => format);
      }
    }
    return readings;
  }

  static List<String> _readableFormats(String cell) => [
    for (final format in _formatsShapedLike(cell))
      if (DatePattern.tryParse(format)!.parseToMs(cell) != null) format,
  ];

  static List<String> _formatsShapedLike(String cell) {
    if (_yearFirstDate.firstMatch(cell)?.group(1) case final separator?) {
      return ['yyyy${separator}MM${separator}dd'];
    }
    if (_longYearDate.firstMatch(cell)?.group(1) case final separator?) {
      return ['dd${separator}MM${separator}yyyy', 'MM${separator}dd${separator}yyyy'];
    }
    if (_shortYearDate.firstMatch(cell)?.group(1) case final separator?) {
      return ['dd${separator}MM${separator}yy', 'MM${separator}dd${separator}yy', 'yy${separator}MM${separator}dd'];
    }
    return _compactDate.hasMatch(cell) ? _compactFormats : const [];
  }

  // ---------------------------------------------------------------------------
  // Amount
  // ---------------------------------------------------------------------------

  int? _amountColumn(int? dateColumn) => _bestColumn((column) {
    if (column == dateColumn) {
      return 0;
    }
    final amounts = [
      for (final record in _records)
        if (dateColumn == null || _hasDate(record, dateColumn)) ?_amountMatch(_cell(record, column)),
    ];
    final hasDecimals = amounts.any((match) => match.group(2) != null);
    final hasNegatives = amounts.any((match) => match.group(0)!.contains(_minus));

    if (hasNegatives) {
      return amounts.length + (hasDecimals ? _signedDecimalScore : _signedScore);
    }
    return hasDecimals ? _decimalScore : amounts.length;
  });

  _MoneyColumns? _moneyColumns(int dateColumn) {
    final rows = _records.where((record) => _hasDate(record, dateColumn)).toList();
    final columns = [
      for (var column = 1; column <= _columnCount; column++)
        if (column != dateColumn && _isPartlyFilledAmount(rows, column)) column,
    ];
    for (final first in columns) {
      for (final second in columns.where((column) => column > first)) {
        if (rows.every((row) => _cell(row, first).isEmpty != _cell(row, second).isEmpty)) {
          return _hasMinus(rows, second) && !_hasMinus(rows, first)
              ? _MoneyColumns(moneyOut: second, moneyIn: first)
              : _MoneyColumns(moneyOut: first, moneyIn: second);
        }
      }
    }
    return null;
  }

  static bool _isPartlyFilledAmount(List<CsvRecord> rows, int column) {
    final cells = rows.map((row) => _cell(row, column)).where((cell) => cell.isNotEmpty).toList();
    final amounts = cells.map(_amountMatch).nonNulls.toList();
    final hasDecimals = amounts.any((match) => match.group(2) != null);
    return hasDecimals && amounts.length == cells.length && cells.length < rows.length;
  }

  static bool _hasMinus(List<CsvRecord> rows, int column) => rows.any((row) => _cell(row, column).contains(_minus));

  String? _decimalSeparator(List<int> columns) {
    final matches = [
      for (final record in _records)
        for (final column in columns) ?_amountMatch(_cell(record, column)),
    ];
    final decimal = matches.map((match) => match.group(2)).nonNulls.firstOrNull;
    if (decimal != null) {
      return decimal;
    }
    return switch (matches.map((match) => match.group(1)).nonNulls.firstOrNull) {
      ImportProfile.dotSeparator => ImportProfile.commaSeparator,
      ImportProfile.commaSeparator => ImportProfile.dotSeparator,
      _ => null,
    };
  }

  static RegExpMatch? _amountMatch(String cell) => _amount.firstMatch(cell.replaceAll(_spaces, ''));

  // ---------------------------------------------------------------------------
  // Text
  // ---------------------------------------------------------------------------

  List<int> _textColumns(List<CsvRecord> rows, Set<int?> taken) {
    final variety = <int, int>{
      for (var column = 1; column <= _columnCount; column++)
        if (!taken.contains(column)) column: rows.map((row) => _cell(row, column)).where(_word.hasMatch).toSet().length,
    };
    final columns = [
      for (final MapEntry(key: column, value: count) in variety.entries)
        if (count > 0) column,
    ]..sort((a, b) => variety[a] == variety[b] ? a.compareTo(b) : variety[b]!.compareTo(variety[a]!));

    return [
      for (final column in columns)
        if (column == columns.first || variety[column]! > 1) column,
    ];
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  bool _isTransaction(CsvRecord record, int? dateColumn, List<int> amountColumns) =>
      dateColumn != null &&
      _hasDate(record, dateColumn) &&
      amountColumns.any((column) => _amountMatch(_cell(record, column)) != null);

  bool _hasDate(CsvRecord record, int dateColumn) => _readableFormats(_cell(record, dateColumn)).isNotEmpty;

  int? _bestColumn(int Function(int column) scoreOf) {
    int? best;
    var bestScore = 0;
    for (var column = 1; column <= _columnCount; column++) {
      final score = scoreOf(column);
      if (score > bestScore) {
        best = column;
        bestScore = score;
      }
    }
    return best;
  }

  static String _cell(CsvRecord record, int column) =>
      column > record.cells.length ? '' : record.cells[column - 1].trim();
}

class _MoneyColumns {
  final int moneyOut;
  final int moneyIn;

  const _MoneyColumns({required this.moneyOut, required this.moneyIn});
}
