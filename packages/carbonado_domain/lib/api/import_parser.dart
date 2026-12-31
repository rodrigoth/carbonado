import 'dart:convert';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/csv.dart';
import 'package:carbonado_domain/util/date_pattern.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:crypto/crypto.dart';

// ---------------------------------------------------------------------------
// CSV file read with an import profile
// ---------------------------------------------------------------------------

class ImportParser {
  static const String _cellSeparator = '\u001F';
  static const String _fingerprintSeparator = '|';
  static const String _minus = '-';
  static const String _space = ' ';
  static final RegExp _amountNoise = RegExp(r'[^0-9,.\-+]');
  static final RegExp _signs = RegExp(r'[-+]');
  static final RegExp _spaces = RegExp(r'\s+');

  final ImportProfile profile;
  final DatePattern datePattern;

  const ImportParser(this.profile, this.datePattern);

  static String? decode(Uint8List bytes, ImportEncoding encoding) {
    try {
      return switch (encoding) {
        ImportEncoding.utf8 => utf8.decode(bytes),
        ImportEncoding.latin1 => latin1.decode(bytes),
      };
    } on FormatException {
      return null;
    }
  }

  ImportPreview parse(String text) {
    final rows = <ImportRow>[];
    final errors = <ImportLineError>[];
    final occurrences = <String, int>{};
    final records = Csv.parse(text, profile.delimiter).skip(profile.skipLines).where((record) => !record.isBlank);

    for (final record in records) {
      final raw = record.cells.join(_cellSeparator);
      final occurrence = occurrences[raw] ?? 0;
      occurrences[raw] = occurrence + 1;
      try {
        rows.add(_row(record, raw, occurrence, rows.length));
      } on _LineFailure catch (failure) {
        errors.add(
          ImportLineError(
            lineNumber: record.lineNumber,
            message: failure.message,
            kind: failure.kind,
            value: failure.value,
            cells: record.cells,
          ),
        );
      }
    }
    return ImportPreview(rows: rows, errors: errors);
  }

  // ---------------------------------------------------------------------------
  // Line parsing
  // ---------------------------------------------------------------------------

  ImportRow _row(CsvRecord record, String raw, int occurrence, int lineIndex) {
    final dateText = _cell(record, profile.dateColumn);
    final dateMs = datePattern.parseToMs(dateText);
    if (dateMs == null) {
      throw _LineFailure(ImportStrings.lineDateInvalid(dateText), ImportLineErrorKind.date, dateText);
    }
    final amountCents = _amount(record);
    final fingerprint = [profile.accountId, raw, occurrence].join(_fingerprintSeparator);
    return ImportRow(
      lineNumber: record.lineNumber,
      lineIndex: lineIndex,
      dateMs: dateMs,
      payee: _joined(record, profile.payeeColumns),
      amountCents: amountCents,
      notes: _joined(record, profile.notesColumns),
      fingerprint: sha256.convert(utf8.encode(fingerprint)).toString(),
    );
  }

  int _amount(CsvRecord record) {
    final amount = _cents(record, profile.amountColumn);
    final moneyOut = _cents(record, profile.moneyOutColumn);
    final moneyIn = _cents(record, profile.moneyInColumn);
    if (amount == null && moneyOut == null && moneyIn == null) {
      throw _LineFailure(ImportStrings.lineAmountInvalid(''), ImportLineErrorKind.amount, '');
    }
    final signedAmount = profile.invertSign ? -(amount ?? 0) : amount ?? 0;
    final total = signedAmount + (moneyIn ?? 0).abs() - (moneyOut ?? 0).abs();
    if (total == 0) {
      throw _LineFailure(ImportStrings.amountZero, ImportLineErrorKind.amountZero, '');
    }
    return total;
  }

  int? _cents(CsvRecord record, int? column) {
    final text = column == null ? '' : _cell(record, column);
    if (text.isEmpty) {
      return null;
    }
    final cleaned = text.replaceAll(_amountNoise, '');
    final negative = cleaned.startsWith(_minus) || cleaned.endsWith(_minus);
    final thousands = profile.decimalSeparator == ImportProfile.commaSeparator
        ? ImportProfile.dotSeparator
        : ImportProfile.commaSeparator;
    final cents = Money.parseToCents(cleaned.replaceAll(_signs, '').replaceAll(thousands, ''));
    if (cents == null) {
      throw _LineFailure(ImportStrings.lineAmountInvalid(text), ImportLineErrorKind.amount, text);
    }
    return negative ? -cents : cents;
  }

  String _joined(CsvRecord record, List<int> columns) => [
    for (final column in columns) _cell(record, column),
  ].where((text) => text.isNotEmpty).join(_space).replaceAll(_spaces, _space);

  String _cell(CsvRecord record, int column) {
    if (column > record.cells.length) {
      throw _LineFailure(ImportStrings.lineMissingColumn(column), ImportLineErrorKind.missingColumn, column.toString());
    }
    return record.cells[column - 1].trim();
  }
}

class _LineFailure implements Exception {
  final String message;
  final ImportLineErrorKind kind;
  final String value;

  const _LineFailure(this.message, this.kind, this.value);
}
