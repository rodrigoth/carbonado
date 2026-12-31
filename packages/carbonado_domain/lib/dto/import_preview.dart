// ---------------------------------------------------------------------------
// One CSV line read with an import profile
// ---------------------------------------------------------------------------

class ImportRow {
  final int lineNumber;
  final int lineIndex;
  final int dateMs;
  final String payee;
  final int amountCents;
  final String notes;
  final String fingerprint;

  const ImportRow({
    required this.lineNumber,
    required this.lineIndex,
    required this.dateMs,
    required this.payee,
    required this.amountCents,
    required this.notes,
    required this.fingerprint,
  });
}

// ---------------------------------------------------------------------------
// CSV line that could not be read
// ---------------------------------------------------------------------------

enum ImportLineErrorKind { date, amount, amountZero, missingColumn }

class ImportLineError {
  final int lineNumber;
  final String message;
  final ImportLineErrorKind kind;
  final String value;
  final List<String> cells;

  const ImportLineError({
    required this.lineNumber,
    required this.message,
    required this.kind,
    required this.value,
    required this.cells,
  });
}

// ---------------------------------------------------------------------------
// CSV file read with an import profile
// ---------------------------------------------------------------------------

class ImportPreview {
  final List<ImportRow> rows;
  final List<ImportLineError> errors;

  const ImportPreview({required this.rows, required this.errors});
}

// ---------------------------------------------------------------------------
// Outcome of staging a file
// ---------------------------------------------------------------------------

class ImportStageResult {
  final int stagedCount;
  final int alreadyImportedCount;
  final int alreadyStagedCount;
  final List<ImportLineError> errors;

  const ImportStageResult({
    required this.stagedCount,
    required this.alreadyImportedCount,
    required this.alreadyStagedCount,
    required this.errors,
  });
}
