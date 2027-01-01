import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/dto/backup/backup_file.dart';
import 'package:carbonado_domain/dto/key_record.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/vault/key_folder.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../vault/test_vault.dart';

// ---------------------------------------------------------------------------
// Backup service test suite
// ---------------------------------------------------------------------------

void main() {
  const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);
  late Directory directory;
  late BackupService backups;
  late LocalStore store;
  late VaultService vault;

  String pathOf(String name) => '${directory.path}${Platform.pathSeparator}$name';

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('carbonado_backup_test');
    await createTestVault(directory);
    vault = testVaultIn(directory);
    final key = (await vault.unlock(testPassword)).data!;
    store = LocalStore.open(key: key, path: pathOf(AppDatabase.fileName))..accounts.save(checking);
    backups = BackupService(store, vault, const NullLogService());
  });

  tearDown(() {
    store.close();
    directory.deleteSync(recursive: true);
  });

  test('a backup of the open database opens in another folder with the same password', () async {
    final path = pathOf(backups.suggestedName);

    expect(backups.save(path).ok, isTrue);

    final backup = BackupFile.tryParse(File(path).readAsBytesSync())!;
    final other = Directory(pathOf('other'))..createSync();
    final keys = KeyFolder('${other.path}${Platform.pathSeparator}${KeyFolder.name}');
    backup.keys.forEach(keys.write);
    final databasePath = '${other.path}${Platform.pathSeparator}${AppDatabase.fileName}';
    File(databasePath).writeAsBytesSync(backup.database);
    final key = (await testVaultIn(other).unlock(testPassword)).data!;
    final copy = LocalStore.open(key: key, path: databasePath);
    addTearDown(copy.close);
    expect(copy.accounts.getById(checking.id)!.name, checking.name);
  });

  test('a new backup replaces the file and leaves no temporary file', () {
    final folder = Directory(pathOf('backups'))..createSync();
    final file = File('${folder.path}${Platform.pathSeparator}one.backup')..writeAsStringSync('old');

    expect(backups.save(file.path).ok, isTrue);

    expect(BackupFile.tryParse(file.readAsBytesSync()), isNotNull);
    expect(folder.listSync(), hasLength(1));
  });

  test('a failed backup keeps the existing file', () {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    final before = file.readAsBytesSync();
    Directory('${file.path}.tmp').createSync();

    final result = backups.save(file.path);

    expect(result.code, OpErrorCode.serviceFailure);
    expect(result.message, BackupStrings.saveFailed);
    expect(file.readAsBytesSync(), before);
  });

  test('the status follows the changes after the last backup', () async {
    expect((await backups.status()).savedMs, isNull);
    expect((await backups.status()).hasChanges, isTrue);

    backups.save(pathOf('one.backup'));
    expect((await backups.status()).savedMs, isNotNull);
    expect((await backups.status()).hasChanges, isFalse);

    store.accounts.save(checking.copyWith(name: 'Main'));
    expect((await backups.status()).hasChanges, isTrue);
  });

  test('by default, a discard after a new login keeps the changes of the earlier sessions', () async {
    store.close();
    final key = (await vault.unlock(testPassword)).data!;
    store = LocalStore.open(key: key, path: pathOf(AppDatabase.fileName));
    final history = HistoryService(store, const NullLogService());

    expect(history.unsent().data!.sessionStartIndex, isNull);
    store.accounts.save(checking.copyWith(id: 'acc_2', name: 'Mistake'));

    expect(history.discard().data, 1);
    expect(store.accounts.getAll().single.id, checking.id);
  });

  test('a new change after a discard is a change', () async {
    final history = HistoryService(store, const NullLogService());
    store.accounts.save(checking.copyWith(name: 'Mistake'));
    backups.save(pathOf('one.backup'));

    history.discard(from: history.unsent().data!.lines.first.blockIndex);
    store.accounts.save(checking.copyWith(name: 'Main'));

    expect((await backups.status()).hasChanges, isTrue);
  });

  test('a failed backup does not change the status', () async {
    backups.save(pathOf('missing/one.backup'));
    expect((await backups.status()).savedMs, isNull);
    expect((await backups.status()).hasChanges, isTrue);

    backups.save(pathOf('one.backup'));
    final savedMs = (await backups.status()).savedMs;
    store.accounts.save(checking.copyWith(name: 'Main'));
    backups.save(pathOf('missing/one.backup'));
    expect((await backups.status()).savedMs, savedMs);
    expect((await backups.status()).hasChanges, isTrue);
  });

  test('a new password is a change', () async {
    backups.save(pathOf('one.backup'));

    await vault.changePassword(
      currentPassword: testPassword,
      newPassword: 'another horse',
      confirmPassword: 'another horse',
    );

    expect((await backups.status()).hasChanges, isTrue);
  });

  test('a key file name outside the key folder is not a backup', () {
    backups.save(pathOf('one.backup'));
    final backup = BackupFile.tryParse(File(pathOf('one.backup')).readAsBytesSync())!;
    final key = backup.keys.first;
    final crafted = KeyRecord(
      id: '../outside',
      keyId: key.keyId,
      updatedMs: key.updatedMs,
      mac: key.mac,
      slot: key.slot,
    );

    expect(BackupFile.tryParse(BackupFile(keys: [crafted], database: backup.database).encode()), isNull);
  });

  test('a deleted backup file is not backed up', () async {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    expect((await backups.status()).isBackedUp, isTrue);

    file.deleteSync();

    final status = await backups.status();
    expect(status.isBackedUp, isFalse);
    expect(status.path, file.absolute.path);
  });

  test('verify accepts a good backup, also after a new password, and leaves no copy', () async {
    backups.save(pathOf('one.backup'));
    await vault.changePassword(
      currentPassword: testPassword,
      newPassword: 'another horse',
      confirmPassword: 'another horse',
    );

    expect(backups.verify().ok, isTrue);
    expect(File(pathOf('${AppDatabase.fileName}.verify')).existsSync(), isFalse);
  });

  test('verify refuses a damaged backup', () {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    final bytes = file.readAsBytesSync();
    bytes[bytes.length ~/ 2] ^= 0xFF;
    file.writeAsBytesSync(bytes);

    expect(backups.verify().message, BackupStrings.verifyFailed);
  });

  test('verify refuses a backup whose database does not open and leaves no copy', () {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    final backup = BackupFile.tryParse(file.readAsBytesSync())!;
    file.writeAsBytesSync(BackupFile(keys: backup.keys, database: Uint8List(backup.database.length)).encode());

    expect(backups.verify().message, BackupStrings.verifyFailed);
    expect(File(pathOf('${AppDatabase.fileName}.verify')).existsSync(), isFalse);
  });

  test('verify refuses the backup of other data', () async {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    final other = Directory(pathOf('other'))..createSync();
    final otherVault = await createTestVault(other);
    final backup = BackupFile.tryParse(file.readAsBytesSync())!;
    file.writeAsBytesSync(BackupFile(keys: otherVault.keyRecords, database: backup.database).encode());

    expect(backups.verify().message, BackupStrings.verifyFailed);
  });

  test('verify reports a missing backup', () {
    expect(backups.verify().message, BackupStrings.fileMissing);

    backups.save(pathOf('one.backup'));
    File(pathOf('one.backup')).deleteSync();
    expect(backups.verify().message, BackupStrings.fileMissing);
  });

  test('a missing folder is refused', () {
    expect(backups.save(pathOf('missing/one.backup')).message, BackupStrings.saveFailed);
  });

  test('a damaged, truncated or unknown file is not a backup', () {
    final file = File(pathOf('one.backup'));
    backups.save(file.path);
    final bytes = file.readAsBytesSync();
    final damaged = [...bytes];
    damaged[bytes.length ~/ 2] ^= 0xFF;

    expect(BackupFile.tryParse(damaged), isNull);
    expect(BackupFile.tryParse(bytes.sublist(0, bytes.length ~/ 2)), isNull);
    expect(BackupFile.tryParse('text'.codeUnits), isNull);
    expect(BackupFile.tryParse(gzip.encode('{"format":2}'.codeUnits)), isNull);
  });
}
