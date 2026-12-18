import 'package:test/test.dart';
import 'package:carbonado_domain/util/csv.dart';
import 'package:carbonado_domain/util/date_pattern.dart';

// ---------------------------------------------------------------------------
// CSV reader and date pattern test suite
// ---------------------------------------------------------------------------

void main() {
  List<List<String>> cells(String text, [String delimiter = ';']) => [
    for (final record in Csv.parse(text, delimiter)) record.cells,
  ];

  group('Csv.parse', () {
    test('splits lines and cells by the delimiter', () {
      expect(cells('a;b;c\n1;2;3\n'), [
        ['a', 'b', 'c'],
        ['1', '2', '3'],
      ]);
    });

    test('keeps the last line without a line break and empty cells', () {
      expect(cells('a;;c\n1;2;'), [
        ['a', '', 'c'],
        ['1', '2', ''],
      ]);
    });

    test('reads quoted cells with delimiters, escaped quotes and line breaks', () {
      expect(cells('"1,5";"say ""hi""";"two\nlines"', ';'), [
        ['1,5', 'say "hi"', 'two\nlines'],
      ]);
    });

    test('ignores carriage returns and a byte order mark', () {
      expect(cells('﻿a,b\r\n1,2\r\n', ','), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });

    test('line numbers count the line breaks inside quotes', () {
      final records = Csv.parse('"a\nb";1\nc;2\n', ';');

      expect([for (final record in records) record.lineNumber], [1, 3]);
    });

    test('a record with only spaces is blank', () {
      final records = Csv.parse('a;b\n ; \n', ';');

      expect([for (final record in records) record.isBlank], [false, true]);
    });
  });

  group('DatePattern', () {
    int ms(int year, int month, int day) => DateTime.utc(year, month, day).millisecondsSinceEpoch;

    test('reads day first, year first and short year formats', () {
      expect(DatePattern.tryParse('dd/MM/yyyy')!.parseToMs('05/11/2026'), ms(2026, 11, 5));
      expect(DatePattern.tryParse('yyyy-MM-dd')!.parseToMs('2026-11-05'), ms(2026, 11, 5));
      expect(DatePattern.tryParse('d.M.yy')!.parseToMs('5.11.26'), ms(2026, 11, 5));
    });

    test('trims the value and accepts one digit day and month', () {
      expect(DatePattern.tryParse('dd/MM/yyyy')!.parseToMs(' 5/1/2026 '), ms(2026, 1, 5));
    });

    test('rejects impossible dates and text that does not fit', () {
      final pattern = DatePattern.tryParse('dd/MM/yyyy')!;

      expect(pattern.parseToMs('31/02/2026'), isNull);
      expect(pattern.parseToMs('2026-11-05'), isNull);
      expect(pattern.parseToMs(''), isNull);
    });

    test('a format needs exactly one day, month and year', () {
      expect(DatePattern.tryParse('MM/yyyy'), isNull);
      expect(DatePattern.tryParse('dd/MM/dd/yyyy'), isNull);
      expect(DatePattern.tryParse('dd/MM'), isNull);
      expect(DatePattern.tryParse(''), isNull);
    });
  });
}
