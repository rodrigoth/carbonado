import 'dart:io';

import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/dto/backup/backup_file.dart';
import 'package:carbonado_domain/dto/backup/backup_status.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';

// ---------------------------------------------------------------------------
// Backup of the database and the keys in one file
// ---------------------------------------------------------------------------

class BackupService extends PlatformNotifier {
  static const String savedMsKey = 'backup_saved_ms';
  static const String savedStateKey = 'backup_saved_state';
  static const String savedPathKey = 'backup_saved_path';
  static const String _namePrefix = 'carbonado';
  static const String _tempSuffix = '.tmp';
  static const String _verifySuffix = '.verify';

  final LocalStore _store;
  final VaultService _vault;
  final LogService _log;

  BackupService(this._store, this._vault, this._log);

  Future<BackupStatus> status() async {
    final savedMs = int.tryParse(_store.meta(savedMsKey) ?? '');
    final path = _store.meta(savedPathKey) ?? '';
    final hasChanges = _store.meta(savedStateKey) != _state;
    return BackupStatus(
      savedMs: savedMs,
      path: path,
      fileExists: path.isNotEmpty && await File(path).exists(),
      hasChanges: hasChanges,
    );
  }

  String get suggestedName => '$_namePrefix-${_store.deviceId}${BackupFile.extension}';

  OpResult<void> save(String path) {
    final previousMs = _store.meta(savedMsKey);
    final previousState = _store.meta(savedStateKey);
    final previousPath = _store.meta(savedPathKey);
    _mark(
      ms: '${DateTime.now().millisecondsSinceEpoch}',
      state: _state,
      path: File(path).absolute.path,
    );
    try {
      final backup = BackupFile(keys: _vault.keyRecords, database: File(_store.database.path).readAsBytesSync());
      File('$path$_tempSuffix')
        ..writeAsBytesSync(backup.encode(), flush: true)
        ..renameSync(path);
    } on FileSystemException catch (error) {
      _mark(ms: previousMs, state: previousState, path: previousPath);
      return failWithLog(
        _log,
        code: OpErrorCode.serviceFailure,
        message: BackupStrings.saveFailed,
        detail: 'Backup to $path failed: $error',
      );
    }
    _log.info('Backup saved to $path');
    notifyListeners();
    return const OpResult.ok();
  }

  OpResult<void> verify() {
    final file = File(_store.meta(savedPathKey) ?? '');
    if (!file.existsSync()) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: BackupStrings.fileMissing,
        detail: 'Backup check rejected: no file at "${file.path}"',
      );
    }
    final copy = File('${_store.database.path}$_verifySuffix');
    try {
      final backup = BackupFile.tryParse(file.readAsBytesSync());
      if (backup != null) copy.writeAsBytesSync(backup.database);
      if (backup == null || !_vault.opensData(records: backup.keys, databasePath: copy.path)) {
        return failWithLog(
          _log,
          code: OpErrorCode.invalidValue,
          message: BackupStrings.verifyFailed,
          detail: 'Backup check of ${file.path} failed: damaged file or other key',
        );
      }
    } on FileSystemException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.serviceFailure,
        message: BackupStrings.readFailed,
        detail: 'Backup check of ${file.path} failed: $error',
      );
    } finally {
      if (copy.existsSync()) copy.deleteSync();
    }
    _log.info('Backup check of ${file.path} succeeded');
    return const OpResult.ok();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String get _state => [
    '${_store.blocks.count}',
    ?_store.blocks.last(_store.deviceId)?.hash,
    ..._vault.keyFileMacs.toList()..sort(),
  ].join(',');

  void _mark({required String? ms, required String? state, required String? path}) {
    _store
      ..setMeta(savedMsKey, ms ?? '')
      ..setMeta(savedStateKey, state ?? '')
      ..setMeta(savedPathKey, path ?? '');
  }
}
