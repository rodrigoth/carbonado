import 'dart:io';

import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/import_suggester.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/dto/import_suggestion.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/payee_text.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Check settings
// ---------------------------------------------------------------------------

const _usage = 'Usage: dart run tool/check_import_suggestions.dart <data-folder>';
const _noPassword = 'No password is set in this folder.';
const _passwordPrompt = 'Password: ';
const _tokenVariable = 'CARBONADO_TOKEN';
const _noRows = 'No imported transaction to check.';
const _targetPercent = 95.0;
const _groupCount = 10;
const _similarities = [0.40, 0.50, 0.55, 0.60, 0.65, 0.70, 0.80, 0.90];
const _agreements = [0.50, 0.60, 0.70, 0.80, 1.0];
const _columnWidth = 12;
const _monthLength = 7;

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln(_usage);
    exit(64);
  }
  const log = NullLogService();
  final folder = '${args.first}${Platform.pathSeparator}';
  final vault = VaultService(log, path: '$folder${VaultService.folderName}');
  final login = LoginService(
    vault,
    WebDavAccountService(vault, log, path: '$folder${WebDavAccountService.fileName}'),
    log,
    databasePath: '$folder${AppDatabase.fileName}',
  );
  if (!login.hasPassword) {
    stderr.writeln(_noPassword);
    exit(1);
  }
  final token = Platform.environment[_tokenVariable];
  final unlocked = token == null
      ? await login.loginWithPassword(_readPassword())
      : await login.loginWithToken(token);
  final store = login.store;
  if (store == null) {
    stderr.writeln(unlocked.message);
    exit(1);
  }
  checkSuggestions(store).forEach(stdout.writeln);
  login.logout();
}

// ---------------------------------------------------------------------------
// Check
// ---------------------------------------------------------------------------

List<String> checkSuggestions(LocalStore store) {
  final batches = _batches(store);
  final rowCount = batches.fold(0, (sum, batch) => sum + batch.rows.length);
  if (rowCount == 0) return [_noRows];

  final rows = [for (final batch in batches) ...batch.rows];
  final months = {for (final row in rows) DayDate.format(row.dateOccurred).substring(0, _monthLength)};
  final emptyCount = rows.where((row) => PayeeText.of(payee: row.payee, notes: row.notes).isEmpty).length;
  final scores = [
    for (final similarity in _similarities)
      for (final agreement in _agreements) _score(batches, similarity, agreement),
  ];
  final accepted = [
    for (final score in scores)
      if (score.correctPercent >= _targetPercent) score,
  ]..sort((a, b) => b.suggestedCount.compareTo(a.suggestedCount));
  return [
    '$rowCount imported transactions checked, from ${months.length} different months.',
    '$emptyCount have no word in their payee or notes.',
    'Each tenth is compared with the rest of the transactions.',
    '',
    ['Similarity', 'Agreement', 'Suggested', 'Correct'].map((title) => title.padRight(_columnWidth)).join(),
    for (final score in scores) score.line(rowCount),
    '',
    if (accepted.isEmpty)
      'No limits reach ${_targetPercent.round()}% of correct suggestions.'
    else
      'Most suggestions with at least ${_targetPercent.round()}% correct: '
          'similarity ${accepted.first.similarity}, agreement ${accepted.first.agreement}.',
  ];
}

List<_Batch> _batches(LocalStore store) {
  final imports = ImportService(store, const NullLogService());
  final batches = <_Batch>[];
  for (final account in store.accounts.getAll()) {
    final history = imports.suggestionHistory(account.id);
    final imported = [
      for (final transaction in history)
        if (transaction.accountId == account.id && transaction.importFingerprint != null) transaction,
    ]..sort((a, b) => a.dateOccurred.compareTo(b.dateOccurred));
    for (var group = 0; group < _groupCount; group++) {
      final rows = {for (var index = group; index < imported.length; index += _groupCount) imported[index]};
      batches.add(
        _Batch(
          rows: rows.toList(),
          others: [
            for (final transaction in history)
              if (!rows.contains(transaction)) transaction,
          ],
        ),
      );
    }
  }
  return batches;
}

_Score _score(List<_Batch> batches, double similarity, double agreement) {
  var suggestedCount = 0;
  var correctCount = 0;
  for (final batch in batches) {
    final suggester = ImportSuggester(batch.others, similarityMin: similarity, agreementMin: agreement);
    for (final row in batch.rows) {
      final suggestion = suggester.suggest(_staged(row));
      if (suggestion == null) continue;

      suggestedCount++;
      if (suggestion == ImportSuggestion(categoryId: row.categoryId, transferAccountId: row.transferAccountId)) {
        correctCount++;
      }
    }
  }
  return _Score(
    similarity: similarity,
    agreement: agreement,
    suggestedCount: suggestedCount,
    correctCount: correctCount,
  );
}

StagedTransaction _staged(Transaction transaction) => StagedTransaction(
  id: transaction.id,
  accountId: transaction.accountId,
  fingerprint: transaction.importFingerprint!,
  lineIndex: 0,
  dateMs: transaction.dateOccurred,
  payee: transaction.payee,
  amountCents: transaction.amountCents,
  notes: transaction.notes,
);

// ---------------------------------------------------------------------------
// Results
// ---------------------------------------------------------------------------

class _Batch {
  final List<Transaction> rows;
  final List<Transaction> others;

  const _Batch({required this.rows, required this.others});
}

class _Score {
  final double similarity;
  final double agreement;
  final int suggestedCount;
  final int correctCount;

  const _Score({
    required this.similarity,
    required this.agreement,
    required this.suggestedCount,
    required this.correctCount,
  });

  double get correctPercent => suggestedCount == 0 ? 0 : 100 * correctCount / suggestedCount;

  String line(int rowCount) => [
    similarity.toStringAsFixed(2),
    agreement.toStringAsFixed(2),
    _percent(100 * suggestedCount / rowCount),
    suggestedCount == 0 ? '-' : _percent(correctPercent),
  ].map((cell) => cell.padRight(_columnWidth)).join();

  String _percent(double value) => '${value.toStringAsFixed(1)}%';
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _readPassword() {
  stdout.write(_passwordPrompt);
  stdin.echoMode = false;
  final password = stdin.readLineSync() ?? '';
  stdin.echoMode = true;
  stdout.writeln();
  return password;
}
