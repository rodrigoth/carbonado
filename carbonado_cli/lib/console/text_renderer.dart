import 'dart:math';

import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/command/command_output.dart';

// ---------------------------------------------------------------------------
// Text renderer
// ---------------------------------------------------------------------------

const _columnGap = '  ';
const _directorySuffix = '/';
const _resultColumns = [CliStrings.resultColumnField, CliStrings.resultColumnValue];
const _lineBreak = '\n';
const _headerUnderline = '-';
const _blankLine = '';
const _wordSeparator = ' ';
const _minimumColumnWidth = 1;
final _controlCharacters = RegExp(r'[\x00-\x08\x0B-\x1F\x7F-\x9F]');

final class ListingEntry {
  final String name;
  final String label;
  final bool isDirectory;

  const ListingEntry({required this.name, required this.label, required this.isDirectory});
}

String directoryLabel(String name) => '$name$_directorySuffix';

List<String> renderListing(List<ListingEntry> entries, {required int width}) {
  if (entries.isEmpty) return const [];

  final header = [CliStrings.listingColumnName, CliStrings.listingColumnDescription];
  final rows = [
    for (final entry in entries) [entry.isDirectory ? directoryLabel(entry.name) : entry.name, entry.label],
  ];
  return [_blankLine, ..._renderGrid(header, rows, width), _blankLine];
}

List<String> renderOutput(CommandOutput output, {required int width}) {
  return switch (output) {
    MessageOutput(:final text) => _renderTable(_resultColumns, [
      for (final line in text.split(_lineBreak)) [CliStrings.resultLabel, line],
    ], width),
    FieldsOutput(:final fields) => _renderTable(_resultColumns, [
      for (final field in fields) [field.label, field.value],
    ], width),
    TableOutput(:final columns, :final rows, :final note) => [
      ..._renderTable(columns, [for (final row in rows) row.cells], width),
      if (note != null) ...[..._wrap(note, width), _blankLine],
    ],
  };
}

List<String> renderMessage(String message, {required int width}) =>
    renderOutput(MessageOutput(message), width: width);

List<String> _renderTable(List<String> columns, List<List<String>> rows, int width) =>
    [_blankLine, ..._renderGrid(columns, rows, width), _blankLine];

List<String> _renderGrid(List<String> columns, List<List<String>> cells, int width) {
  final rows = [
    for (final row in cells) [for (final cell in row) cell.replaceAll(_controlCharacters, '')],
  ];
  final widths = _fitWidths(columns, _columnWidths([columns, ...rows]), width);
  final cellLines = [
    for (final row in rows) [for (var index = 0; index < widths.length; index++) _wrap(row[index], widths[index])],
  ];
  final separateRows = cellLines.any((cells) => cells.any((lines) => lines.length > 1));
  final underline = [for (final columnWidth in widths) _headerUnderline * columnWidth];
  return [
    _alignRow(columns, widths),
    _alignRow(underline, widths),
    for (var index = 0; index < cellLines.length; index++) ...[
      if (separateRows && index > 0) _blankLine,
      ..._renderRow(cellLines[index], widths),
    ],
  ];
}

List<int> _columnWidths(List<List<String>> rows) {
  final widths = <int>[];
  for (final row in rows) {
    for (var index = 0; index < row.length; index++) {
      if (index == widths.length) widths.add(0);
      widths[index] = row[index].split(_lineBreak).map((line) => line.length).fold(widths[index], max);
    }
  }
  return widths;
}

List<int> _fitWidths(List<String> columns, List<int> natural, int width) {
  final available = width - _columnGap.length * (natural.length - 1);
  if (_sum(natural) <= available) return natural;

  List<int> capped(int cap) => [
    for (var index = 0; index < natural.length; index++) max(columns[index].length, min(natural[index], cap)),
  ];

  var low = _minimumColumnWidth;
  var high = natural.reduce(max);
  while (low < high) {
    final middle = (low + high + 1) ~/ 2;
    if (_sum(capped(middle)) <= available) {
      low = middle;
    } else {
      high = middle - 1;
    }
  }
  return capped(low);
}

int _sum(List<int> values) => values.reduce((total, value) => total + value);

List<String> _wrap(String text, int width) => [
  for (final line in text.split(_lineBreak)) ..._wrapLine(line, width),
];

List<String> _wrapLine(String text, int width) {
  final lines = <String>[];
  var line = _blankLine;
  for (final word in text.split(_wordSeparator)) {
    for (final piece in _chunks(word, width)) {
      if (line.isEmpty) {
        line = piece;
      } else if (line.length + _wordSeparator.length + piece.length <= width) {
        line = '$line$_wordSeparator$piece';
      } else {
        lines.add(line);
        line = piece;
      }
    }
  }
  lines.add(line);
  return lines;
}

List<String> _chunks(String word, int width) {
  if (word.length <= width) return [word];
  return [
    for (var start = 0; start < word.length; start += width) word.substring(start, min(start + width, word.length)),
  ];
}

List<String> _renderRow(List<List<String>> cellLines, List<int> widths) {
  final height = cellLines.map((lines) => lines.length).reduce(max);
  return [
    for (var line = 0; line < height; line++)
      _alignRow([for (final lines in cellLines) line < lines.length ? lines[line] : _blankLine], widths),
  ];
}

String _alignRow(List<String> row, List<int> widths) {
  final cells = [
    for (var index = 0; index < row.length; index++)
      index == row.length - 1 ? row[index] : row[index].padRight(widths[index]),
  ];
  return cells.join(_columnGap).trimRight();
}
