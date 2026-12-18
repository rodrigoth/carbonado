import 'package:sqlite3/sqlite3.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Operation result helpers
// ---------------------------------------------------------------------------

OpResult<T> failWithLog<T>(
  LogService log, {
  required OpErrorCode code,
  required String message,
  required String detail,
}) {
  log.warn(detail);
  return OpResult.fail(code: code, message: message);
}

OpResult<R> resolveIdPrefix<T, R>(
  LogService log, {
  required String id,
  required List<T> Function(String prefix) startingWith,
  required String Function(T item) idOf,
  required String notFoundMessage,
  required String ambiguousMessage,
  required String subject,
  required OpResult<R> Function(T item) action,
}) {
  final prefix = id.trim();
  final matches = prefix.isEmpty ? <T>[] : startingWith(prefix);
  final exact = [
    for (final item in matches)
      if (idOf(item) == prefix) item,
  ];
  return switch (exact.isEmpty ? matches : exact) {
    [final item] => action(item),
    [] => failWithLog(
      log,
      code: OpErrorCode.notFound,
      message: notFoundMessage,
      detail: '$subject rejected: nothing starts with "$id"',
    ),
    final ambiguous => failWithLog(
      log,
      code: OpErrorCode.invalidValue,
      message: ambiguousMessage,
      detail: '$subject rejected: "$id" matches ${ambiguous.length} rows',
    ),
  };
}

OpResult<T> runWrite<T>(LogService log, String action, T Function() write) {
  try {
    final result = write();
    log.info('$action succeeded');
    return OpResult.okData(result);
  } on SqliteException catch (error) {
    log.error('$action failed: $error');
    return OpResult.fail(code: OpErrorCode.repositoryFailure, message: StorageStrings.writeFailed);
  }
}
