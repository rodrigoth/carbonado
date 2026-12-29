import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/database/database_encryption.dart';
import 'package:carbonado_domain/dto/backup/backup_key.dart';
import 'package:carbonado_domain/dto/created_agent_token.dart';
import 'package:carbonado_domain/dto/key_exchange.dart';
import 'package:carbonado_domain/dto/key_record.dart';
import 'package:carbonado_domain/dto/key_slot.dart';
import 'package:carbonado_domain/dto/shared_key.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_domain/vault/key_folder.dart';
import 'package:carbonado_domain/vault/recovery_code.dart';
import 'package:carbonado_domain/vault/slot_cipher.dart';
import 'package:carbonado_domain/vault/sync_cipher.dart';
import 'package:carbonado_domain/vault/vault_keys.dart';
import 'package:carbonado_domain/vault/webdav_key_folder.dart';
import 'package:carbonado_platform/config/application_paths.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Vault: master key locked by one key slot per secret
// ---------------------------------------------------------------------------

class VaultService {
  static const String folderName = KeyFolder.name;
  static const int passwordMinLength = 8;
  static const int passwordMaxLength = 30;
  static const String agentTokenPrefix = 'cbd_';
  static const String _tokenSeparator = '.';

  final KeyFolder _local;
  final LogService _log;
  final Argon2Params _argon2;

  Uint8List? _masterKey;
  _PendingSlots? _pending;

  VaultService(LogService log, {String? path, Argon2Params argon2 = SlotCipher.defaultArgon2})
    : this._(log, path ?? ApplicationPaths.filePath(folderName), argon2);

  VaultService._(this._log, String path, this._argon2) : _local = KeyFolder(path);

  bool get exists => _local.read().any((record) => record.slot?.type == KeySlotType.password);

  String get personName => _slotOf(_slots(), KeySlotType.password)?.name ?? '';

  List<KeySlot> get agentSlots => [
    for (final slot in _slots())
      if (slot.type == KeySlotType.agent) slot,
  ]..sort((a, b) => (a.createdMs ?? 0).compareTo(b.createdMs ?? 0));

  List<KeyRecord> get keyRecords => _local.read();

  int? get recoveryCreatedMs {
    final key = _masterKey;
    if (key == null) return null;
    return [
      for (final record in _records())
        if (record.slot?.type == KeySlotType.recovery && VaultKeys.verify(record, key)) record.updatedMs,
    ].firstOrNull;
  }

  Set<String> get keyFileMacs {
    final key = _masterKey;
    return key == null ? const {} : _macsOf(_verified(_local.read(), key).values);
  }

  SyncCipher? get syncCipher {
    final key = _masterKey;
    return key == null ? null : SyncCipher(VaultKeys.syncKey(key));
  }

  SyncCipher? get accountCipher {
    final key = _masterKey;
    return key == null ? null : SyncCipher(VaultKeys.accountKey(key));
  }

  // ---------------------------------------------------------------------------
  // Create, unlock and recover
  // ---------------------------------------------------------------------------

  Future<OpResult<String>> create({
    required String name,
    required String password,
    required String confirmPassword,
  }) async {
    final trimmed = name.trim();
    if (exists) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.exists,
        detail: 'Vault create rejected: ${_local.path} has a password',
      );
    }
    if (trimmed.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: VaultStrings.nameRequired,
        detail: 'Vault create rejected: empty name',
      );
    }
    final invalid = _checkPassword(password, confirmPassword, 'Vault create');
    if (invalid != null) return invalid;

    final masterKey = SlotCipher.randomBytes(SlotCipher.keyLength);
    final code = RecoveryCode.generate();
    final slots = [
      await SlotCipher.passwordSlot(
        id: newId(),
        name: trimmed,
        password: password,
        masterKey: masterKey,
        argon2: _argon2,
      ),
      await SlotCipher.recoverySlot(id: newId(), code: RecoveryCode.normalize(code), masterKey: masterKey),
    ];
    _pending = _PendingSlots(slots: slots, removed: const [], masterKey: masterKey, action: 'Vault create');
    return OpResult.okData(code);
  }

  Future<OpResult<Uint8List>> unlock(String password) async {
    if (!exists) return _missing();
    final opened = await _openFirst(_currentPasswords(_records()), KeySlotType.password, password);
    if (opened == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: LoginStrings.passwordWrong,
        detail: 'Vault unlock rejected: wrong password',
      );
    }
    return _unlocked(opened.masterKey, 'the password slot ${opened.slot.id}');
  }

  Future<OpResult<Uint8List>> unlockWithToken(String token) async {
    final opened = await _openToken(_slots(), token);
    if (opened == null) return _invalidToken();
    return _unlocked(opened.masterKey, 'the agent slot "${opened.slot.name}" (${opened.slot.id})');
  }

  Future<OpResult<String>> recover({
    required String recoveryCode,
    required String newPassword,
    required String confirmPassword,
    String name = '',
    bool Function(Uint8List masterKey)? opensData,
  }) async {
    final invalid = _checkPassword(newPassword, confirmPassword, 'Vault recover');
    if (invalid != null) return invalid;
    final records = _records();
    final slots = [for (final record in records) ?record.slot];
    if (_slotOf(slots, KeySlotType.recovery) == null) return _missingSlot(KeySlotType.recovery);

    final opened = await _openFirst(slots, KeySlotType.recovery, RecoveryCode.normalize(recoveryCode));
    if (opened == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: LoginStrings.recoveryCodeWrong,
        detail: 'Vault recover rejected: wrong recovery code',
      );
    }

    final masterKey = opened.masterKey;
    if (opensData != null && !opensData(masterKey)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.recoveryOtherData,
        detail: 'Vault recover rejected: the recovery slot ${opened.slot.id} does not open the data',
      );
    }
    final own = _ownSlots(records, masterKey);
    final password = _slotOf(own, KeySlotType.password);
    final code = RecoveryCode.generate();
    _pending = _PendingSlots(
      slots: [
        await SlotCipher.passwordSlot(
          id: password?.id ?? newId(),
          name: password?.name ?? name.trim(),
          password: newPassword,
          masterKey: masterKey,
          argon2: _argon2,
        ),
        await SlotCipher.recoverySlot(id: newId(), code: RecoveryCode.normalize(code), masterKey: masterKey),
      ],
      removed: [
        for (final slot in own)
          if (slot.type == KeySlotType.recovery || (slot.type == KeySlotType.password && slot.id != password?.id))
            slot.id,
      ],
      masterKey: masterKey,
      action: 'Vault recover with the recovery slot ${opened.slot.id}',
    );
    return OpResult.okData(code);
  }

  Future<OpResult<void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    const action = 'Password change';
    final masterKey = _masterKey;
    if (masterKey == null) return _locked(action);
    final invalid = _checkPassword(newPassword, confirmPassword, action);
    if (invalid != null) return _forward(invalid);
    final slot = _slotOf(_ownSlots(_records(), masterKey), KeySlotType.password);
    if (slot == null) return _missingSlot(KeySlotType.password);

    if (await SlotCipher.open(slot, currentPassword) == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: LoginStrings.passwordWrong,
        detail: '$action rejected: wrong current password',
      );
    }
    final changed = await SlotCipher.passwordSlot(
      id: slot.id,
      name: slot.name ?? '',
      password: newPassword,
      masterKey: masterKey,
      argon2: _argon2,
    );
    final written = _writing('$action of the password slot ${slot.id}', () => _writeSlot(slot.id, masterKey, changed));
    if (!written.ok) return written;
    _log.info('Password changed in the password slot ${slot.id}');
    return const OpResult.ok();
  }

  Future<OpResult<String>> newRecoveryCode(String currentPassword) async {
    const action = 'Recovery code change';
    final masterKey = _masterKey;
    if (masterKey == null) return _locked(action);
    final own = _ownSlots(_records(), masterKey);
    final password = _slotOf(own, KeySlotType.password);
    if (password == null) return _missingSlot(KeySlotType.password);
    if (await SlotCipher.open(password, currentPassword) == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: LoginStrings.passwordWrong,
        detail: '$action rejected: wrong current password',
      );
    }

    final code = RecoveryCode.generate();
    _pending = _PendingSlots(
      slots: [await SlotCipher.recoverySlot(id: newId(), code: RecoveryCode.normalize(code), masterKey: masterKey)],
      removed: [
        for (final slot in own)
          if (slot.type == KeySlotType.recovery) slot.id,
      ],
      masterKey: masterKey,
      action: action,
    );
    return OpResult.okData(code);
  }

  OpResult<Uint8List> savePending() {
    final pending = _pending;
    if (pending == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.missing,
        detail: 'Vault save rejected: no pending key slots',
      );
    }
    final written = _writing(pending.action, () {
      for (final slot in pending.slots) {
        _writeSlot(slot.id, pending.masterKey, slot);
      }
      for (final id in pending.removed) {
        _writeSlot(id, pending.masterKey, null);
      }
    });
    if (!written.ok) return _forward(written);
    _pending = null;
    _masterKey = pending.masterKey;
    return OpResult.okData(pending.masterKey);
  }

  void lock() {
    final pendingKey = _pending?.masterKey;
    pendingKey?.fillRange(0, pendingKey.length, 0);
    _pending = null;
    final key = _masterKey;
    if (key == null) return;
    key.fillRange(0, key.length, 0);
    _masterKey = null;
    _log.info('Vault locked');
  }

  bool opensData({required List<KeyRecord> records, required String databasePath}) {
    final key = _masterKey;
    return key != null &&
        _sharedKeyOf(records, key, isAgent: false) != null &&
        DatabaseEncryption.opensWith(databasePath, key);
  }

  // ---------------------------------------------------------------------------
  // Agent slots
  // ---------------------------------------------------------------------------

  Future<OpResult<CreatedAgentToken>> addAgentSlot(String name) async {
    final masterKey = _masterKey;
    if (masterKey == null) return _locked('Agent slot create');

    final id = newId();
    final secret = base64Url.encode(SlotCipher.randomBytes(SlotCipher.keyLength)).replaceAll('=', '');
    final slot = await SlotCipher.agentSlot(id: id, name: name, token: secret, masterKey: masterKey);
    final written = _writing('Agent slot create "$name" ($id)', () => _writeSlot(id, masterKey, slot));
    if (!written.ok) return _forward(written);
    return OpResult.okData(CreatedAgentToken(id: id, name: name, token: '$agentTokenPrefix$id$_tokenSeparator$secret'));
  }

  OpResult<void> removeAgentSlot(String id) {
    final masterKey = _masterKey;
    if (masterKey == null) return _locked('Agent slot revoke');
    return _writing('Agent slot revoke ($id)', () => _writeSlot(id, masterKey, null));
  }

  // ---------------------------------------------------------------------------
  // Keys on the WebDAV server
  // ---------------------------------------------------------------------------

  Future<OpResult<KeyExchange>> exchangeKeys(WebDavClient client) async {
    const action = 'Key exchange';
    final key = _masterKey;
    if (key == null) return _locked(action);
    final remoteFolder = WebDavKeyFolder(client);
    final remoteRecords = await remoteFolder.read();
    final remote = _verified(remoteRecords, key);
    if (remoteRecords.isNotEmpty && remote.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.otherKey,
        message: SyncStrings.otherKey,
        detail: '$action rejected: no key file in ${client.account.url} has this master key',
      );
    }

    final local = _verified(_local.read(), key);
    final sent = <KeyRecord>[];
    final received = <KeyRecord>[];
    for (final id in {...local.keys, ...remote.keys}) {
      final mine = local[id];
      final theirs = remote[id];
      if (mine != null && (theirs == null || _newestFirst(mine, theirs) < 0)) {
        sent.add(mine);
      } else if (theirs != null && (mine == null || _newestFirst(theirs, mine) < 0)) {
        received.add(theirs);
      }
    }
    for (final record in sent) {
      await remoteFolder.write(record);
    }
    final written = _writing('$action of ${received.length} key files', () => received.forEach(_local.write));
    if (!written.ok) return _forward(written);
    if (sent.length + received.length > 0) _log.info('$action: ${sent.length} sent, ${received.length} received');
    return OpResult.okData(
      KeyExchange(
        sentCount: sent.length,
        serverMacs: _macsOf({...remote, for (final record in sent) record.id: record}.values),
      ),
    );
  }

  Future<OpResult<SharedKey>> openSharedKey(WebDavClient client, String secret) async {
    final records = await WebDavKeyFolder(client).read();
    if (records.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: VaultStrings.noSharedKeys,
        detail: 'Vault join rejected: no key files in ${client.account.url}',
      );
    }

    final sorted = [...records]..sort(_newestFirst);
    final isToken = secret.trim().startsWith(agentTokenPrefix);
    final masterKey = isToken
        ? (await _openToken([for (final record in sorted) ?record.slot], secret))?.masterKey
        : (await _openFirst(_currentPasswords(sorted), KeySlotType.password, secret))?.masterKey;
    if (masterKey == null) return isToken ? _invalidToken() : _wrongSharedPassword();

    final shared = _sharedKeyOf(records, masterKey, isAgent: isToken);
    return shared == null ? _wrongSharedPassword() : OpResult.okData(shared);
  }

  Future<OpResult<BackupKey>> openBackupKey(List<KeyRecord> records, String secret) async {
    final sorted = [...records]..sort(_newestFirst);
    final byPassword = await _openFirst(_currentPasswords(sorted), KeySlotType.password, secret);
    final opened =
        byPassword ??
        await _openFirst(
          [for (final record in sorted) ?record.slot],
          KeySlotType.recovery,
          RecoveryCode.normalize(secret),
        );
    final shared = opened == null ? null : _sharedKeyOf(records, opened.masterKey, isAgent: false);
    if (shared == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: BackupStrings.secretWrong,
        detail: 'Backup rejected: no password or recovery slot opens with the secret',
      );
    }
    return OpResult.okData(BackupKey(shared: shared, byRecoveryCode: byPassword == null));
  }

  OpResult<Uint8List> useSharedKey(SharedKey shared) {
    final written = _writing('Vault join of the shared key', () {
      final previous = _local.read();
      final records = {for (final record in shared.records) record.id: record};
      for (final mine in _verified(previous, shared.masterKey).values) {
        if (_keepsOnJoin(mine, records[mine.id], shared)) records[mine.id] = mine;
      }
      records.values.forEach(_local.write);
      for (final record in previous) {
        if (!records.containsKey(record.id)) _local.delete(record.id);
      }
    });
    if (!written.ok) return _forward(written);
    _masterKey = shared.masterKey;
    return OpResult.okData(shared.masterKey);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<KeyRecord> _records() => [..._local.read()]..sort(_newestFirst);

  List<KeySlot> _slots() => [for (final record in _records()) ?record.slot];

  static int _newestFirst(KeyRecord a, KeyRecord b) {
    final byDate = b.updatedMs.compareTo(a.updatedMs);
    return byDate == 0 ? b.mac.compareTo(a.mac) : byDate;
  }

  static List<KeySlot> _ownSlots(List<KeyRecord> records, Uint8List masterKey) => [
    for (final record in records)
      if (VaultKeys.verify(record, masterKey)) ?record.slot,
  ];

  static List<KeySlot> _currentPasswords(List<KeyRecord> records) {
    final keyIds = <String>{};
    return [
      for (final record in records)
        if (record.slot case final slot? when slot.type == KeySlotType.password && keyIds.add(record.keyId)) slot,
    ];
  }

  KeySlot? _slotOf(List<KeySlot> slots, KeySlotType type) => slots.where((slot) => slot.type == type).firstOrNull;

  Future<_OpenedSlot?> _openToken(List<KeySlot> slots, String token) async {
    final parts = token.trim().replaceFirst(agentTokenPrefix, '').split(_tokenSeparator);
    final slot = slots
        .where((candidate) => candidate.type == KeySlotType.agent && candidate.id == parts.first)
        .firstOrNull;
    if (slot == null || parts.length != 2) return null;
    final masterKey = await SlotCipher.open(slot, parts.last);
    return masterKey == null ? null : _OpenedSlot(slot: slot, masterKey: masterKey);
  }

  Future<_OpenedSlot?> _openFirst(List<KeySlot> slots, KeySlotType type, String secret) async {
    for (final slot in slots.where((slot) => slot.type == type)) {
      final masterKey = await SlotCipher.open(slot, secret);
      if (masterKey != null) return _OpenedSlot(slot: slot, masterKey: masterKey);
    }
    return null;
  }

  SharedKey? _sharedKeyOf(List<KeyRecord> records, Uint8List masterKey, {required bool isAgent}) {
    final verified = _verified(records, masterKey).values.toList();
    if (!verified.any((record) => record.slot != null)) return null;
    return SharedKey(masterKey: masterKey, records: verified, isAgent: isAgent);
  }

  static bool _keepsOnJoin(KeyRecord mine, KeyRecord? theirs, SharedKey shared) {
    final isPassword = [mine, theirs].any((record) => record?.slot?.type == KeySlotType.password);
    if (isPassword && !shared.isAgent) return false;
    return theirs == null || _newestFirst(mine, theirs) < 0;
  }

  static Set<String> _macsOf(Iterable<KeyRecord> records) => {for (final record in records) record.mac};

  Map<String, KeyRecord> _verified(List<KeyRecord> records, Uint8List masterKey) => {
    for (final record in records)
      if (VaultKeys.verify(record, masterKey)) record.id: record,
  };

  OpResult<Uint8List> _unlocked(Uint8List masterKey, String slotDescription) {
    _masterKey = masterKey;
    _log.info('Vault unlocked with $slotDescription');
    return OpResult.okData(masterKey);
  }

  void _writeSlot(String id, Uint8List masterKey, KeySlot? slot) {
    final replacedMs = _verified(_local.read(), masterKey)[id]?.updatedMs ?? 0;
    final updatedMs = max(DateTime.now().millisecondsSinceEpoch, replacedMs + 1);
    _local.write(VaultKeys.sign(id: id, masterKey: masterKey, updatedMs: updatedMs, slot: slot));
  }

  OpResult<void> _writing(String action, void Function() write) {
    try {
      write();
    } on FileSystemException catch (error) {
      _log.error('$action failed: $error');
      return OpResult.fail(code: OpErrorCode.serviceFailure, message: VaultStrings.fileWriteFailed);
    }
    return const OpResult.ok();
  }

  OpResult<String>? _checkPassword(String password, String confirmPassword, String action) {
    if (password.length < passwordMinLength) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: VaultStrings.passwordTooShort(passwordMinLength),
        detail: '$action rejected: password shorter than $passwordMinLength',
      );
    }
    if (password.length > passwordMaxLength) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: VaultStrings.passwordTooLong(passwordMaxLength),
        detail: '$action rejected: password longer than $passwordMaxLength',
      );
    }
    if (password != confirmPassword) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: VaultStrings.passwordMismatch,
        detail: '$action rejected: confirmation differs',
      );
    }
    return null;
  }

  OpResult<T> _missing<T>() => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: VaultStrings.missing,
    detail: 'Vault rejected: no password in ${_local.path}',
  );

  OpResult<T> _missingSlot<T>(KeySlotType type) => failWithLog(
    _log,
    code: OpErrorCode.serviceFailure,
    message: VaultStrings.fileUnreadable,
    detail: 'Vault rejected: no readable ${type.name} slot in ${_local.path}',
  );

  OpResult<T> _invalidToken<T>() => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: LoginStrings.tokenInvalid,
    detail: 'Vault unlock rejected: no agent slot opens with the token',
  );

  OpResult<T> _wrongSharedPassword<T>() => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: LoginStrings.passwordWrong,
    detail: 'Vault join rejected: no shared password slot opens with the password',
  );

  OpResult<T> _locked<T>(String action) => failWithLog(
    _log,
    code: OpErrorCode.notAllowed,
    message: VaultStrings.locked,
    detail: '$action rejected: vault is locked',
  );

  OpResult<T> _forward<T>(OpResult<Object?> failed) => OpResult.fail(
    code: failed.code ?? OpErrorCode.serviceFailure,
    message: failed.message ?? VaultStrings.fileUnreadable,
  );
}

class _OpenedSlot {
  final KeySlot slot;
  final Uint8List masterKey;

  const _OpenedSlot({required this.slot, required this.masterKey});
}

class _PendingSlots {
  final List<KeySlot> slots;
  final List<String> removed;
  final Uint8List masterKey;
  final String action;

  const _PendingSlots({required this.slots, required this.removed, required this.masterKey, required this.action});
}
