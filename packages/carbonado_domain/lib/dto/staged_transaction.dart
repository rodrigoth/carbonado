import 'package:carbonado_domain/entities/transaction.dart';

// ---------------------------------------------------------------------------
// Imported row waiting in the staging area
// ---------------------------------------------------------------------------

class StagedTransaction {
  final String id;
  final String accountId;
  final String fingerprint;
  final int lineIndex;
  final int dateMs;
  final String payee;
  final int amountCents;
  final String notes;

  const StagedTransaction({
    required this.id,
    required this.accountId,
    required this.fingerprint,
    required this.lineIndex,
    required this.dateMs,
    required this.payee,
    required this.amountCents,
    required this.notes,
  });
}

// ---------------------------------------------------------------------------
// Staged row with its possible duplicates
// ---------------------------------------------------------------------------

class StagedLine {
  final StagedTransaction row;
  final Transaction? match;

  const StagedLine({required this.row, this.match});
}
