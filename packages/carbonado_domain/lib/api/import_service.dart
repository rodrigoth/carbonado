import 'dart:convert';
import 'dart:typed_data';

import 'package:carbonado_domain/api/import_detector.dart';
import 'package:carbonado_domain/api/import_parser.dart';
import 'package:carbonado_domain/api/import_suggester.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/dto/import_mapping.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/csv.dart';
import 'package:carbonado_domain/util/date_pattern.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// CSV import with a staging area
// ---------------------------------------------------------------------------

class ImportService {
  static const int matchWindowDays = 3;
  static const int matchWindowMs = matchWindowDays * Duration.millisecondsPerDay;
  static const int sampleLineCount = 6;
  static const int formatLineCount = 50;
  static const List<String> delimiterCandidates = [';', ',', '\t', '|'];

  final LocalStore _store;
  final LogService _log;
  final TransactionService _transactions;

  ImportService(this._store, this._log) : _transactions = TransactionService(_store, _log);

  // ---------------------------------------------------------------------------
  // Profiles
  // ---------------------------------------------------------------------------

  ImportProfile? profile(String accountId) => _store.importProfiles.getByAccount(accountId);

  OpResult<ImportProfile> saveProfile({
    required String accountId,
    required String delimiter,
    required int dateColumn,
    required String dateFormat,
    int? amountColumn,
    int? moneyOutColumn,
    int? moneyInColumn,
    String encoding = 'utf8',
    int skipLines = 1,
    String decimalSeparator = ImportProfile.commaSeparator,
    bool invertSign = false,
    List<int> payeeColumns = const [],
    List<int> notesColumns = const [],
  }) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    if (account.archived) {
      return _accountArchived(accountId);
    }
    final delimiterFailure = _checkDelimiter<ImportProfile>(delimiter);
    if (delimiterFailure != null) {
      return delimiterFailure;
    }
    final parsedEncoding = _parseEncoding(encoding);
    if (parsedEncoding == null) {
      return _invalidEncoding(encoding);
    }
    if (!ImportProfile.decimalSeparators.contains(decimalSeparator)) {
      return _invalid(
        ImportStrings.decimalSeparatorInvalid(decimalSeparator, ImportProfile.decimalSeparators),
        'Import profile rejected: decimal separator "$decimalSeparator"',
      );
    }
    if (skipLines < 0) {
      return _invalid(ImportStrings.skipLinesInvalid, 'Import profile rejected: skip lines $skipLines');
    }
    final amountColumns = [?amountColumn, ?moneyOutColumn, ?moneyInColumn];
    if (amountColumns.isEmpty) {
      return _invalid(ImportStrings.amountColumnRequired, 'Import profile rejected: no amount column');
    }
    final columns = [dateColumn, ...amountColumns, ...payeeColumns, ...notesColumns];
    if (columns.any((column) => column < 1)) {
      return _invalid(ImportStrings.columnInvalid, 'Import profile rejected: columns $columns');
    }
    final format = dateFormat.trim();
    if (DatePattern.tryParse(format) == null) {
      return _invalid(
        ImportStrings.dateFormatInvalid(dateFormat),
        'Import profile rejected: date format "$dateFormat"',
      );
    }

    final profile = ImportProfile(
      accountId: account.id,
      delimiter: delimiter,
      encoding: parsedEncoding,
      skipLines: skipLines,
      dateColumn: dateColumn,
      dateFormat: format,
      amountColumn: amountColumn,
      moneyOutColumn: moneyOutColumn,
      moneyInColumn: moneyInColumn,
      decimalSeparator: decimalSeparator,
      invertSign: invertSign,
      payeeColumns: payeeColumns,
      notesColumns: notesColumns,
    );
    return runWrite(_log, 'Import profile save ${account.id}', () {
      _store.importProfiles.save(profile);
      return profile;
    });
  }

  ImportFileFormat detectFormat(Uint8List bytes) {
    final utf8Text = ImportParser.decode(bytes, ImportEncoding.utf8);
    final text = utf8Text ?? latin1.decode(bytes);
    final lines = const LineSplitter().convert(text).where((line) => line.trim().isNotEmpty).take(formatLineCount);
    int count(String delimiter) => lines.fold(0, (sum, line) => sum + delimiter.allMatches(line).length);
    final delimiter = delimiterCandidates.reduce(
      (best, candidate) => count(candidate) > count(best) ? candidate : best,
    );
    return ImportFileFormat(
      delimiter: delimiter,
      encoding: utf8Text == null ? ImportEncoding.latin1 : ImportEncoding.utf8,
    );
  }

  ImportMapping detectMapping(Uint8List bytes, {String? delimiter, int? dateColumn, int? amountColumn}) {
    final detected = detectFormat(bytes);
    final format = ImportFileFormat(delimiter: delimiter ?? detected.delimiter, encoding: detected.encoding);
    final records = Csv.parse(ImportParser.decode(bytes, format.encoding)!, format.delimiter);
    return ImportDetector(records).detect(format, dateColumn: dateColumn, amountColumn: amountColumn);
  }

  OpResult<List<ImportSampleLine>> sample(
    Uint8List bytes, {
    required String delimiter,
    String encoding = 'utf8',
    int firstLine = 0,
  }) {
    final delimiterFailure = _checkDelimiter<List<ImportSampleLine>>(delimiter);
    if (delimiterFailure != null) {
      return delimiterFailure;
    }
    final parsedEncoding = _parseEncoding(encoding);
    if (parsedEncoding == null) {
      return _invalidEncoding(encoding);
    }
    final text = ImportParser.decode(bytes, parsedEncoding);
    if (text == null) {
      return _unreadable(parsedEncoding);
    }
    final records = Csv.parse(text, delimiter);
    final lines = [
      for (var index = firstLine; index < records.length; index++)
        if (!records[index].isBlank)
          ImportSampleLine(index: index, lineNumber: records[index].lineNumber, cells: records[index].cells),
    ];
    return OpResult.okData(lines.take(sampleLineCount).toList());
  }

  // ---------------------------------------------------------------------------
  // Staging
  // ---------------------------------------------------------------------------

  OpResult<ImportPreview> preview(String accountId, Uint8List bytes) =>
      _withFile(accountId, bytes, (_, preview) => OpResult.okData(preview));

  OpResult<ImportPreview> previewWith(ImportProfile profile, Uint8List bytes) {
    final text = ImportParser.decode(bytes, profile.encoding);
    return text == null ? _unreadable(profile.encoding) : OpResult.okData(_parse(profile, text));
  }

  OpResult<ImportStageResult> stage(String accountId, Uint8List bytes) =>
      _withFile(accountId, bytes, (account, preview) {
        if (preview.rows.isEmpty && preview.errors.isNotEmpty) {
          return _noLineReadable(account.id, preview.errors, _store.importProfiles.getByAccount(account.id)!);
        }
        final fresh = <ImportRow>[];
        var alreadyImportedCount = 0;
        final refreshed = <ImportRow>[];
        for (final row in preview.rows) {
          if (_store.stagedTransactions.hasFingerprint(row.fingerprint)) {
            refreshed.add(row);
            continue;
          }
          if (_store.transactions.byFingerprint(row.fingerprint) != null) {
            alreadyImportedCount++;
          }
          fresh.add(row);
        }
        for (final error in preview.errors) {
          _log.warn('Import stage ${account.id}: line ${error.lineNumber} skipped: ${error.message}');
        }
        return runWrite(
          _log,
          'Import stage ${account.id} (${fresh.length} of ${preview.rows.length} rows)',
          () => _store.database.transaction(() {
            for (final row in refreshed) {
              _store.stagedTransactions.refresh(row);
            }
            for (final row in fresh) {
              _store.stagedTransactions.insert(
                StagedTransaction(
                  id: newId(),
                  accountId: account.id,
                  fingerprint: row.fingerprint,
                  lineIndex: row.lineIndex,
                  dateMs: row.dateMs,
                  payee: row.payee,
                  amountCents: row.amountCents,
                  notes: row.notes,
                ),
              );
            }
            return ImportStageResult(
              stagedCount: fresh.length,
              alreadyImportedCount: alreadyImportedCount,
              alreadyStagedCount: refreshed.length,
              errors: preview.errors,
            );
          }),
        );
      });

  List<StagedLine> list({String? accountId}) {
    final rows = _store.stagedTransactions.list(accountId: accountId);
    final suggesters = {
      if (suggestionsEnabled)
        for (final id in {for (final row in rows) row.accountId}) id: ImportSuggester(suggestionHistory(id)),
    };
    return [
      for (final row in rows)
        StagedLine(row: row, match: _matchOf(row), suggestion: suggesters[row.accountId]?.suggest(row)),
    ];
  }

  bool get suggestionsEnabled => SettingsService.importSuggestionsIn(_store);

  List<Transaction> suggestionHistory(String accountId) {
    final accounts = {for (final account in _store.accounts.getAll()) account.id: account};
    final categoryIds = {
      for (final category in _store.categories.getAll())
        if (!category.archived) category.id,
    };
    bool isUsable(Transaction transaction) {
      final categoryId = transaction.categoryId;
      final transferAccountId = transaction.transferAccountId;
      return (categoryId != null || transferAccountId != null) &&
          (categoryId == null || categoryIds.contains(categoryId)) &&
          (transferAccountId == null || !(accounts[transferAccountId]?.archived ?? true)) &&
          transferAccountId != accountId &&
          accounts[transaction.accountId]?.onBudget == accounts[accountId]?.onBudget;
    }

    return _store.transactions.query('deleted = 0 AND is_system = 0', const []).where(isUsable).toList();
  }

  int stagedCount() => _store.stagedTransactions.count();

  // ---------------------------------------------------------------------------
  // Posting
  // ---------------------------------------------------------------------------

  OpResult<Transaction> post(
    String id, {
    String? categoryId,
    String? transferAccountId,
    String? notes,
    String? budgetMonth,
  }) => _withRow(
    id,
    (row) => _store.database.transaction(() {
      final posted = _create(
        row,
        categoryId: categoryId,
        transferAccountId: transferAccountId,
        notes: notes ?? row.notes,
        budgetMonth: budgetMonth,
      );
      if (posted.ok) {
        _store.stagedTransactions.delete(row.id);
      }
      return posted;
    }),
  );

  OpResult<int> postSuggested({String? accountId}) {
    var postedCount = 0;
    String? warning;
    for (final line in list(accountId: accountId).where((line) => line.canPostSuggested)) {
      if (_isOtherSideOfPosted(line.row)) continue;

      final posted = post(
        line.row.id,
        categoryId: line.suggestion!.categoryId,
        transferAccountId: line.suggestion!.transferAccountId,
      );
      if (!posted.ok) return posted.map((_) => postedCount);

      warning ??= posted.warning;
      postedCount++;
    }
    _log.info('Import post suggested ${accountId ?? 'accounts'}: $postedCount posted');
    return OpResult.okData(postedCount).withWarning(warning);
  }

  OpResult<Transaction> link(String id, {String? transactionId}) => _withRow(id, (row) {
    final match = transactionId == null ? _matchOf(row) : _store.transactions.getById(transactionId);
    if (match == null) {
      return transactionId == null
          ? _invalid(ImportStrings.noMatch, 'Import link ${row.id} rejected: no match')
          : failWithLog(
              _log,
              code: OpErrorCode.notFound,
              message: TransactionStrings.notFound,
              detail: 'Import link ${row.id} rejected: transaction $transactionId not found',
            );
    }
    if (match.deleted || match.isSystem || match.accountId != row.accountId) {
      return _invalid(
        ImportStrings.transactionNotLinkable,
        'Import link ${row.id} rejected: transaction ${match.id} is deleted, a system row or in another account',
      );
    }
    return runWrite(
      _log,
      'Import link ${row.id} -> ${match.id}',
      () => _store.database.transaction(() {
        _store.stagedTransactions.delete(row.id);
        return _store.transactions.save(
          match.isReconciled
              ? match.copyWith(importFingerprint: row.fingerprint)
              : match.copyWith(
                  importFingerprint: row.fingerprint,
                  payee: match.payee.isEmpty ? row.payee : null,
                  notes: match.notes.isEmpty ? row.notes : null,
                  dateOccurred: row.dateMs,
                ),
        );
      }),
    );
  });

  OpResult<void> discard(String id) =>
      _withRow(id, (row) => runWrite(_log, 'Import discard ${row.id}', () => _store.stagedTransactions.delete(row.id)));

  OpResult<int> discardAll({String? accountId}) => runWrite(
    _log,
    'Import discard all ${accountId ?? 'accounts'}',
    () => _store.stagedTransactions.deleteAll(accountId: accountId),
  );

  OpResult<int> discardDuplicates({String? accountId}) => runWrite(
    _log,
    'Import discard duplicates ${accountId ?? 'accounts'}',
    () => _store.database.transaction(() {
      final duplicates = [
        for (final row in _store.stagedTransactions.list(accountId: accountId))
          if (_matchOf(row) != null) row.id,
      ];
      for (final id in duplicates) {
        _store.stagedTransactions.delete(id);
      }
      return duplicates.length;
    }),
  );

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<T> _withFile<T>(String accountId, Uint8List bytes, OpResult<T> Function(Account, ImportPreview) action) {
    final account = _activeAccount(accountId);
    if (account == null) {
      return _accountNotFound(accountId);
    }
    if (account.archived) {
      return _accountArchived(accountId);
    }
    final profile = _store.importProfiles.getByAccount(account.id);
    if (profile == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: ImportStrings.profileNotFound,
        detail: 'Import rejected: account ${account.id} has no profile',
      );
    }
    final text = ImportParser.decode(bytes, profile.encoding);
    if (text == null) {
      return _unreadable(profile.encoding);
    }
    return action(account, _parse(profile, text));
  }

  ImportPreview _parse(ImportProfile profile, String text) =>
      ImportParser(profile, DatePattern.tryParse(profile.dateFormat)!).parse(text);

  OpResult<T> _withRow<T>(String id, OpResult<T> Function(StagedTransaction row) action) => resolveIdPrefix(
    _log,
    id: id,
    startingWith: _store.stagedTransactions.startingWith,
    idOf: (row) => row.id,
    notFoundMessage: ImportStrings.stagedNotFound(id),
    ambiguousMessage: ImportStrings.stagedAmbiguous(id),
    subject: 'Import',
    action: action,
  );

  OpResult<Transaction> _create(
    StagedTransaction row, {
    String? categoryId,
    String? transferAccountId,
    required String notes,
    String? budgetMonth,
  }) {
    final date = DayDate.format(row.dateMs);
    if (transferAccountId == null) {
      return _transactions.create(
        accountId: row.accountId,
        amountCents: row.amountCents,
        date: date,
        categoryId: categoryId,
        payee: row.payee,
        notes: notes,
        budgetMonth: budgetMonth,
        importFingerprint: row.fingerprint,
      );
    }
    final outgoing = row.amountCents < 0;
    return _transactions
        .createTransfer(
          fromAccountId: outgoing ? row.accountId : transferAccountId,
          toAccountId: outgoing ? transferAccountId : row.accountId,
          amountCents: row.amountCents.abs(),
          date: date,
          categoryId: categoryId,
          payee: row.payee,
          notes: notes,
          budgetMonth: budgetMonth,
          fromImportFingerprint: outgoing ? row.fingerprint : null,
          toImportFingerprint: outgoing ? null : row.fingerprint,
        )
        .map((pair) => pair.firstWhere((side) => side.accountId == row.accountId));
  }

  bool _isOtherSideOfPosted(StagedTransaction row) {
    final match = _matchOf(row);
    return match != null && match.importFingerprint == null;
  }

  Transaction? _matchOf(StagedTransaction row) =>
      _store.transactions.byFingerprint(row.fingerprint) ??
      _store.transactions.closest(
        accountId: row.accountId,
        amountCents: row.amountCents,
        dateMs: row.dateMs,
        windowMs: matchWindowMs,
      );

  ImportEncoding? _parseEncoding(String value) => ImportEncoding.values.asNameMap()[value.trim()];

  Account? _activeAccount(String id) {
    final account = _store.accounts.getById(id);
    return account == null || account.deleted ? null : account;
  }

  // ---------------------------------------------------------------------------
  // Failure helpers
  // ---------------------------------------------------------------------------

  OpResult<T>? _checkDelimiter<T>(String delimiter) => delimiter.length == 1
      ? null
      : _invalid(ImportStrings.delimiterInvalid, 'Import rejected: delimiter "$delimiter"');

  OpResult<T> _invalidEncoding<T>(String encoding) => _invalid(
    ImportStrings.encodingInvalid(encoding, [for (final value in ImportEncoding.values) value.name]),
    'Import rejected: encoding "$encoding"',
  );

  OpResult<T> _noLineReadable<T>(String accountId, List<ImportLineError> errors, ImportProfile profile) {
    final first = errors.first;
    final message = switch (first.kind) {
      ImportLineErrorKind.date => ImportStrings.noLineDate(first.value, profile.dateFormat),
      ImportLineErrorKind.amount => ImportStrings.noLineAmount(first.value, profile.decimalSeparator),
      ImportLineErrorKind.missingColumn => ImportStrings.noLineColumn(first.value),
      ImportLineErrorKind.amountZero => ImportStrings.noLineReadableGeneric,
    };
    return _invalid(
      message,
      'Import stage $accountId rejected: all ${errors.length} lines failed, first: ${first.message}',
    );
  }

  OpResult<T> _unreadable<T>(ImportEncoding encoding) =>
      _invalid(ImportStrings.fileUnreadable, 'Import rejected: file is not valid ${encoding.name}');

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);

  OpResult<T> _accountArchived<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: AccountStrings.archived,
    detail: 'Import rejected: account $id archived',
  );

  OpResult<T> _accountNotFound<T>(String id) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AccountStrings.notFound,
    detail: 'Import rejected: account $id not found or deleted',
  );
}
