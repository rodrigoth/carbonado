import 'dart:io';
import 'dart:typed_data';

import 'package:carbonado_domain/api/op_helpers.dart';

import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/database_encryption.dart';
import 'package:carbonado_domain/demo/demo_data.dart';
import 'package:carbonado_domain/dto/backup/backup_file.dart';
import 'package:carbonado_domain/dto/shared_key.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';
import 'package:sqlite3/sqlite3.dart';

// ---------------------------------------------------------------------------
// Login service (password for people, tokens for agents)
// ---------------------------------------------------------------------------

class LoginService extends PlatformNotifier {
  static const String lockSuffix = '.lock';
  static const String _restoreSuffix = '.restore';

  final VaultService _vault;
  final WebDavAccountService _accounts;
  final LogService _log;
  final String _databasePath;
  final ChangeSource _source;

  LocalStore? _store;
  RandomAccessFile? _lock;
  bool _agent = false;
  bool _demo = false;
  bool _newUser = false;

  LoginService(this._vault, this._accounts, this._log, {String? databasePath, this._source = ChangeSource.user})
    : _databasePath = databasePath ?? AppDatabase.defaultPath;

  bool get isLoggedIn => _store != null;

  bool get isAgent => _agent;

  bool get isDemo => _demo;

  bool get isNewUser => _newUser;

  bool get hasPassword => _vault.exists;

  bool get hasData => File(_databasePath).existsSync();

  int? get recoveryCreatedMs => _vault.recoveryCreatedMs;

  String get userName => _vault.personName;

  LocalStore? get store => _store;

  // ---------------------------------------------------------------------------
  // First run and recovery
  // ---------------------------------------------------------------------------

  Future<OpResult<String>> createPassword({
    required String name,
    required String password,
    required String confirmPassword,
  }) async {
    if (hasData && !hasPassword) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.dataExists,
        detail: 'Vault create rejected: $_databasePath exists without a password slot',
      );
    }
    final created = await _vault.create(name: name, password: password, confirmPassword: confirmPassword);
    _newUser = created.ok;
    return created;
  }

  Future<OpResult<String>> recover({
    required String recoveryCode,
    required String newPassword,
    required String confirmPassword,
    String name = '',
  }) => _vault.recover(
    recoveryCode: recoveryCode,
    newPassword: newPassword,
    confirmPassword: confirmPassword,
    name: name,
    opensData: (masterKey) => !hasData || DatabaseEncryption.opensWith(_databasePath, masterKey),
  );

  Future<OpResult<void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async => _demo
      ? _notInDemo('Password change')
      : _vault.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        );

  Future<OpResult<String>> newRecoveryCode(String currentPassword) async =>
      _demo ? _notInDemo('New recovery code') : _vault.newRecoveryCode(currentPassword);

  OpResult<void> saveNewRecoveryCode() {
    final saved = _vault.savePending();
    if (saved.ok) _log.info('New recovery code saved');
    return saved.map((_) {});
  }

  OpResult<void> confirmRecoveryCodeSaved() {
    final refused = _takeLock();
    if (refused != null) return refused;
    return _openSession(_vault.savePending(), agent: false, action: 'Password login after the recovery code was saved');
  }

  // ---------------------------------------------------------------------------
  // Login / logout
  // ---------------------------------------------------------------------------

  Future<OpResult<void>> loginWithPassword(String password) async =>
      _openSession(await _vault.unlock(password), agent: false, action: 'Password login');

  Future<OpResult<void>> loginWithToken(String token) async =>
      _openSession(await _vault.unlockWithToken(token), agent: true, action: 'Agent token login');

  void openDemo() {
    if (isLoggedIn) return;

    final store = LocalStore.inMemory(source: _source);
    DemoData(store).fill();
    store.startSession();
    _store = store;
    _demo = true;
    _log.info('Demo opened');
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Join a WebDAV server
  // ---------------------------------------------------------------------------

  Future<OpResult<void>> join({
    required String url,
    required String user,
    required String appPassword,
    required String secret,
    String? certificateSha256,
  }) async {
    if (_demo) return _notInDemo('Join');

    final checked = await _accounts.check(
      url: url,
      user: user,
      password: appPassword,
      certificateSha256: certificateSha256,
    );
    final account = checked.data;
    if (account == null) return checked;

    return _withClient(account, 'Join of ${account.url}', (client) async {
      final opened = await _vault.openSharedKey(client, secret);
      final shared = opened.data;
      if (shared == null) return opened;

      final current = _store;
      final joined = current == null ? _joinLoggedOut(shared, account.url) : _switchKey(current, shared, account.url);
      if (!joined.ok) return joined;
      _store?.setSentKeyFiles({for (final record in shared.records) record.mac});
      final stored = await _accounts.store(account);
      return stored.ok ? joined : stored;
    });
  }

  // ---------------------------------------------------------------------------
  // Restore a backup
  // ---------------------------------------------------------------------------

  Future<OpResult<void>> restore({required String path, required String secret}) async {
    if (_demo) return _notInDemo('Restore');
    if (hasData || hasPassword) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: BackupStrings.dataExists,
        detail: 'Restore of $path rejected: $_databasePath or its keys exist',
      );
    }

    final BackupFile? backup;
    try {
      backup = BackupFile.tryParse(File(path).readAsBytesSync());
    } on FileSystemException catch (error) {
      return _failed('Backup read of $path', error, BackupStrings.readFailed);
    }
    if (backup == null) return _invalidBackup('$path is not a backup file');

    final opened = await _vault.openBackupKey(backup.keys, secret);
    final key = opened.data;
    if (key == null) return opened;

    final refused = _takeLock();
    if (refused != null) return refused;
    final written = _writeDatabase(backup.database, key.shared.masterKey);
    if (!written.ok) {
      _releaseLock();
      return written;
    }
    final used = _vault.useSharedKey(key.shared);
    if (!used.ok) File(_databasePath).deleteSync();
    if (!used.ok || !key.byRecoveryCode) return _openSession(used, agent: false, action: 'Restore of $path');

    _releaseLock();
    _vault.lock();
    _log.info('Restore of $path succeeded, a new password is needed');
    return const OpResult.ok();
  }

  // ---------------------------------------------------------------------------
  // Logout
  // ---------------------------------------------------------------------------

  void logoutAfterIdle(int minutes) {
    _log.info('Auto log off after $minutes minutes without use');
    logout();
  }

  void logout() {
    _store?.close();
    _store = null;
    _agent = false;
    _demo = false;
    _newUser = false;
    _releaseLock();
    _vault.lock();
    _log.info('Logged out');
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<OpResult<void>> _withClient(
    WebDavAccount account,
    String action,
    Future<OpResult<void>> Function(WebDavClient client) body,
  ) async {
    final client = WebDavClient(account);
    try {
      return await body(client);
    } on WebDavException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.serviceFailure,
        message: error.userMessage,
        detail: '$action failed: ${error.detail}',
      );
    } finally {
      client.close();
    }
  }

  OpResult<void> _joinLoggedOut(SharedKey shared, Uri url) {
    if (File(_databasePath).existsSync() && !DatabaseEncryption.opensWith(_databasePath, shared.masterKey)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.dataOtherKey,
        detail: 'Join rejected: $_databasePath is encrypted with another key',
      );
    }
    final refused = _takeLock();
    if (refused != null) return refused;
    return _openSession(_vault.useSharedKey(shared), agent: shared.isAgent, action: 'Join of $url');
  }

  OpResult<void> _switchKey(LocalStore store, SharedKey shared, Uri url) {
    try {
      store.database.rekey(shared.masterKey);
    } on SqliteException catch (error) {
      return _failed('Database key change of $_databasePath', error, VaultStrings.databaseEncryptFailed);
    }
    final used = _vault.useSharedKey(shared);
    if (!used.ok) return used;
    _log.info('Switched to the shared key of $url');
    return const OpResult.ok();
  }

  OpResult<void> _writeDatabase(Uint8List database, Uint8List key) {
    final staged = File('$_databasePath$_restoreSuffix');
    try {
      staged.writeAsBytesSync(database, flush: true);
      AppDatabase.open(key: key, path: staged.path).close();
      staged.renameSync(_databasePath);
      return const OpResult.ok();
    } on FileSystemException catch (error) {
      return _failed('Database write of ${staged.path}', error, VaultStrings.databaseOpenFailed);
    } on NewerDatabaseException catch (error) {
      return _failed('Database open of ${staged.path}', error, VaultStrings.databaseNewer);
    } on SqliteException catch (error) {
      return _invalidBackup('its database does not open: $error');
    } finally {
      if (staged.existsSync()) staged.deleteSync();
    }
  }

  OpResult<void> _openSession(OpResult<Uint8List> unlocked, {required bool agent, required String action}) {
    final key = unlocked.data;
    if (key == null) {
      _releaseLock();
      return unlocked;
    }
    if (_demo) {
      _releaseLock();
      _vault.lock();
      return _notInDemo(action);
    }
    final refused = _lock == null ? _takeLock() : null;
    if (refused != null) {
      _vault.lock();
      return refused;
    }
    try {
      _store = LocalStore.open(key: key, path: _databasePath, source: _source);
    } on NewerDatabaseException catch (error) {
      return _openFailed(error, VaultStrings.databaseNewer);
    } on OldDatabaseException catch (error) {
      return _openFailed(error, VaultStrings.databaseOld);
    } on SqliteException catch (error) {
      return _openFailed(error, VaultStrings.databaseOpenFailed);
    }
    _agent = agent;
    _log.info('$action succeeded');
    notifyListeners();
    return const OpResult.ok();
  }

  OpResult<void>? _takeLock() {
    final lockPath = '$_databasePath$lockSuffix';
    final RandomAccessFile handle;
    try {
      handle = File(lockPath).openSync(mode: FileMode.append);
    } on FileSystemException catch (error) {
      return _failed('Lock file open of $lockPath', error, VaultStrings.databaseOpenFailed);
    }
    try {
      handle.lockSync(FileLock.exclusive);
    } on FileSystemException {
      handle.closeSync();
      return failWithLog(
        _log,
        code: OpErrorCode.objectInUse,
        message: VaultStrings.databaseInUse,
        detail: 'Database open of $_databasePath refused: another process holds $lockPath',
      );
    }
    _lock = handle;
    return null;
  }

  void _releaseLock() {
    _lock?.closeSync();
    _lock = null;
  }

  OpResult<void> _openFailed(Exception error, String message) {
    _releaseLock();
    _vault.lock();
    return _failed('Database open of $_databasePath', error, message);
  }

  OpResult<void> _invalidBackup(String reason) => failWithLog(
    _log,
    code: OpErrorCode.invalidValue,
    message: BackupStrings.fileInvalid,
    detail: 'Restore rejected: $reason',
  );

  OpResult<T> _notInDemo<T>(String action) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: VaultStrings.notInDemo,
    detail: '$action rejected: the demo is open',
  );

  OpResult<void> _failed(String action, Exception error, String message) {
    _log.error('$action failed: $error');
    return OpResult.fail(code: OpErrorCode.serviceFailure, message: message);
  }
}
