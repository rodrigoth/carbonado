import 'package:test/test.dart';
import 'package:carbonado_domain/api/import_detector.dart';
import 'package:carbonado_domain/dto/import_mapping.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/util/csv.dart';

// ---------------------------------------------------------------------------
// Import detector test suite
// ---------------------------------------------------------------------------

void main() {
  ImportMapping detect(List<String> lines, {String delimiter = ';'}) => ImportDetector(
    Csv.parse(lines.join('\n'), delimiter),
  ).detect(ImportFileFormat(delimiter: delimiter, encoding: ImportEncoding.utf8));

  test('a European file with bank lines and a balance is mapped', () {
    final mapping = detect([
      'Demo Bank;;;;',
      'Account: Checking;;;;',
      'Date;Description;Details;Balance;Amount',
      '25/11/2026;Landlord;Standing order;7.850,00;-1.350,00',
      '26/11/2026;ACME Corp;Transfer;12.050,00;4.200,00',
      '27/11/2026;Market;Debit card;11.987,65;-62,35',
    ]);

    expect(mapping.skipLines, 3);
    expect(mapping.dateColumn, 1);
    expect(mapping.dateFormats, ['dd/MM/yyyy']);
    expect(mapping.payeeColumn, 2);
    expect(mapping.notesColumn, 3);
    expect(mapping.amountColumn, 5);
    expect(mapping.decimalSeparator, ImportProfile.commaSeparator);
  });

  test('a US file is read with the month first', () {
    final mapping = detect(delimiter: ',', [
      'Date,Description,Amount',
      '12/03/2026,Landlord,"-1,350.00"',
      '12/25/2026,Market,-62.35',
    ]);

    expect(mapping.dateFormats, ['MM/dd/yyyy']);
    expect(mapping.ambiguousDate, isNull);
    expect(mapping.amountColumn, 3);
    expect(mapping.decimalSeparator, ImportProfile.dotSeparator);
  });

  test('dates are ambiguous until a day is above 12', () {
    const unclear = ['Date;Description;Amount', '03/12/2026;Market;-10,00', '04/12/2026;Bistro;-20,00'];

    final mapping = detect(unclear);

    expect(mapping.ambiguousDate, '03/12/2026');
    expect(mapping.dateFormats, ['dd/MM/yyyy', 'MM/dd/yyyy']);
    expect(detect([...unclear, '25/12/2026;Cinema;-18,00']).ambiguousDate, isNull);
  });

  test('a short year can be read first or last', () {
    final mapping = detect(['Date;Description;Amount', '26-12-03;Market;-10,00', '26-12-15;Bistro;-20,00']);

    expect(mapping.dateExample, '26-12-03');
    expect(mapping.dateChoices, ['dd-MM-yy', 'yy-MM-dd']);
  });

  test('amounts are money out only when no amount has a minus sign', () {
    const unsigned = ['Date;Description;Amount', '25/12/2026;Market;10,00', '26/12/2026;Bistro;20,00'];

    expect(detect(unsigned).invertSign, isTrue);
    expect(detect([...unsigned, '27/12/2026;Cinema;-18,00']).invertSign, isFalse);
  });

  test('a column of references is not the description', () {
    final mapping = detect([
      'Date;Reference;Description;Amount',
      '25/12/2026;REF1201001;Market;-10,00',
      '26/12/2026;REF1201002;Bistro;-20,00',
    ]);

    expect(mapping.payeeColumn, 3);
    expect(mapping.notesColumn, isNull);
  });

  test('a first transaction without an amount is not skipped as a title', () {
    final mapping = detect([
      'Date;Description;Debit;Credit',
      '25/11/2026;Salary;;2500,00',
      '26/11/2026;Market;45,20;',
      '27/11/2026;Electricity;80,00;',
    ]);

    expect(mapping.amountColumn, isNull);
    expect(mapping.moneyOutColumn, 3);
    expect(mapping.moneyInColumn, 4);
    expect(mapping.skipLines, 1);
  });

  test('the balance is not the amount of a file with debit and credit columns', () {
    final mapping = detect([
      'Date;Description;Debit;Credit;Balance',
      '25/11/2026;Market;45,00;;3455,00',
      '26/11/2026;Salary;;2500,00;5955,00',
      '27/11/2026;Electricity;80,00;;5875,00',
    ]);

    expect(mapping.amountColumn, isNull);
    expect(mapping.moneyOutColumn, 3);
    expect(mapping.moneyInColumn, 4);
    expect(mapping.invertSign, isFalse);
  });

  test('a fee column next to a signed amount is not money in', () {
    final mapping = detect(delimiter: ',', [
      'Date,Description,Amount,Fee,Balance',
      '2026-11-25,Market,-20.00,0.00,80.00',
      '2026-11-26,Subscription,0.00,15.00,65.00',
    ]);

    expect(mapping.amountColumn, 3);
    expect(mapping.moneyOutColumn, isNull);
    expect(mapping.moneyInColumn, isNull);
  });

  test('cheque numbers and references are not money out and money in', () {
    final mapping = detect([
      'Date;Description;Amount;Cheque;Reference',
      '25/11/2026;Plumber;-120,00;1234567;',
      '26/11/2026;Market;-45,20;;884512',
      '27/11/2026;Salary;2500,00;;884730',
    ]);

    expect(mapping.amountColumn, 3);
    expect(mapping.moneyOutColumn, isNull);
    expect(mapping.moneyInColumn, isNull);
  });
}
