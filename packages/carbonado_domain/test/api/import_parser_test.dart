import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/import_parser.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/date_pattern.dart';

// ---------------------------------------------------------------------------
// Import parser test suite
// ---------------------------------------------------------------------------

void main() {
  ImportProfile profile({
    String accountId = 'acc',
    String delimiter = ';',
    int skipLines = 1,
    String dateFormat = 'dd/MM/yyyy',
    String decimalSeparator = ImportProfile.commaSeparator,
    bool invertSign = false,
    List<int> payeeColumns = const [2],
    List<int> notesColumns = const [],
    int? amountColumn = 3,
    int? moneyOutColumn,
    int? moneyInColumn,
  }) => ImportProfile(
    accountId: accountId,
    delimiter: delimiter,
    encoding: ImportEncoding.utf8,
    skipLines: skipLines,
    dateColumn: 1,
    dateFormat: dateFormat,
    amountColumn: amountColumn,
    moneyOutColumn: moneyOutColumn,
    moneyInColumn: moneyInColumn,
    decimalSeparator: decimalSeparator,
    invertSign: invertSign,
    payeeColumns: payeeColumns,
    notesColumns: notesColumns,
  );

  ImportPreview parse(String text, [ImportProfile? custom]) {
    final used = custom ?? profile();
    return ImportParser(used, DatePattern.tryParse(used.dateFormat)!).parse(text);
  }

  List<int> amounts(String cells, [ImportProfile? custom]) => [
    for (final row in parse('Date;Payee;Amount\n$cells', custom).rows) row.amountCents,
  ];

  group('decode', () {
    test('reads UTF-8 and Latin-1 bytes', () {
      expect(ImportParser.decode(Uint8List.fromList(utf8.encode('Café')), ImportEncoding.utf8), 'Café');
      expect(ImportParser.decode(Uint8List.fromList(latin1.encode('Café')), ImportEncoding.latin1), 'Café');
    });

    test('returns null for bytes that are not valid UTF-8', () {
      expect(ImportParser.decode(Uint8List.fromList(latin1.encode('Café')), ImportEncoding.utf8), isNull);
    });
  });

  group('rows', () {
    test('reads date, payee, amount and notes and skips the header', () {
      final preview = parse(
        'Date;Payee;Amount;Ref;Memo\n05/11/2026;Market;-12,50;R1;weekly food\n',
        profile(payeeColumns: [2], notesColumns: [4, 5]),
      );
      final row = preview.rows.single;

      expect(preview.errors, isEmpty);
      expect(row.lineNumber, 2);
      expect(row.lineIndex, 0);
      expect(row.dateMs, DateTime.utc(2026, 11, 5).millisecondsSinceEpoch);
      expect(row.payee, 'Market');
      expect(row.amountCents, -1250);
      expect(row.notes, 'R1 weekly food');
    });

    test('joins payee columns, collapses spaces and drops empty cells', () {
      final row = parse(
        'Date;Payee;Amount;Extra\n05/11/2026;  Super   Market ;-1;\n',
        profile(payeeColumns: [2, 4]),
      ).rows.single;

      expect(row.payee, 'Super Market');
    });

    test('skips blank lines and the configured number of header lines', () {
      final preview = parse(
        'Bank report\nDate;Payee;Amount\n\n05/11/2026;A;-1\n ; ; \n06/11/2026;B;-2\n',
        profile(skipLines: 2),
      );

      expect([for (final row in preview.rows) row.payee], ['A', 'B']);
      expect([for (final row in preview.rows) row.lineIndex], [0, 1]);
    });
  });

  group('amounts', () {
    test('reads comma decimals with dot thousands', () {
      expect(amounts('05/11/2026;A;1.234,56\n05/11/2026;B;-0,5\n05/11/2026;C;7'), [123456, -50, 700]);
    });

    test('reads dot decimals with comma thousands', () {
      expect(
        amounts('05/11/2026;A;"1,234.56"\n05/11/2026;B;-0.5', profile(decimalSeparator: ImportProfile.dotSeparator)),
        [123456, -50],
      );
    });

    test('ignores currency symbols and spaces and accepts a trailing minus', () {
      expect(amounts('05/11/2026;A;€ 12,00\n05/11/2026;B;12,00-\n05/11/2026;C;+3,10 EUR'), [1200, -1200, 310]);
    });

    test('invert sign flips every amount', () {
      expect(amounts('05/11/2026;A;12,00\n05/11/2026;B;-3,00', profile(invertSign: true)), [-1200, 300]);
    });
  });

  group('money columns', () {
    test('a fee is subtracted from the amount', () {
      expect(
        amounts(
          '05/11/2026;Subscription;0,00;15,00\n05/11/2026;Market;-20,00;1,00\n05/11/2026;Bistro;-8,00;0,00',
          profile(moneyOutColumn: 4),
        ),
        [-1500, -2100, -800],
      );
    });

    test('money out is negative and money in is positive, with or without a minus sign', () {
      expect(
        amounts(
          '05/11/2026;Market;45,20;\n05/11/2026;Power;-80,00;\n05/11/2026;Salary;;2.500,00',
          profile(amountColumn: null, moneyOutColumn: 3, moneyInColumn: 4),
        ),
        [-4520, -8000, 250000],
      );
    });
  });

  group('line errors', () {
    test('reports bad dates, bad amounts, zero amounts and missing columns and keeps the good rows', () {
      final preview = parse(
        'Date;Payee;Amount\n'
        '31/02/2026;A;-1\n'
        '05/11/2026;B;abc\n'
        '05/11/2026;C;0,00\n'
        '05/11/2026;D\n'
        '05/11/2026;E;-2\n',
      );

      expect([for (final row in preview.rows) row.payee], ['E']);
      expect([for (final error in preview.errors) error.lineNumber], [2, 3, 4, 5]);
      expect(
        [for (final error in preview.errors) error.message],
        [
          ImportStrings.lineDateInvalid('31/02/2026'),
          ImportStrings.lineAmountInvalid('abc'),
          ImportStrings.amountZero,
          ImportStrings.lineMissingColumn(3),
        ],
      );
      expect(
        [for (final error in preview.errors) error.kind],
        [
          ImportLineErrorKind.date,
          ImportLineErrorKind.amount,
          ImportLineErrorKind.amountZero,
          ImportLineErrorKind.missingColumn,
        ],
      );
      expect([for (final error in preview.errors) error.value], ['31/02/2026', 'abc', '', '3']);
      expect(preview.errors.first.cells, ['31/02/2026', 'A', '-1']);
    });
  });

  group('fingerprint', () {
    const text = 'Date;Payee;Amount\n05/11/2026;A;-1,00\n';

    test('is stable for the same line and account', () {
      expect(parse(text).rows.single.fingerprint, parse(text).rows.single.fingerprint);
    });

    test('changes with the account', () {
      expect(
        parse(text).rows.single.fingerprint,
        isNot(parse(text, profile(accountId: 'other')).rows.single.fingerprint),
      );
    });

    test('does not change with the mapping', () {
      final inverted = parse(text, profile(invertSign: true, payeeColumns: [2, 3])).rows.single;

      expect(inverted.fingerprint, parse(text).rows.single.fingerprint);
      expect(inverted.amountCents, 100);
    });

    test('repeated identical lines get different fingerprints', () {
      final rows = parse('$text${text.split('\n')[1]}\n').rows;

      expect(rows, hasLength(2));
      expect(rows.first.fingerprint, isNot(rows.last.fingerprint));
    });
  });
}
