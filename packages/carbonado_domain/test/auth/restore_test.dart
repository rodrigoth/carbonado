import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/database_encryption.dart';
import 'package:carbonado_domain/dto/backup/backup_file.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/vault/key_folder.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../vault/test_vault.dart';

// ---------------------------------------------------------------------------
// Restore test suite
// ---------------------------------------------------------------------------

const _log = NullLogService();
const _newPassword = 'another horse';
const _checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

void main() {
  late Directory root;
  late Directory laptop;
  late String backupPath;
  late String recoveryCode;
  final opened = <LoginService>[];

  LoginService loginIn(Directory directory) {
    final vault = testVaultIn(directory);
    final login = LoginService(
      vault,
      WebDavAccountService(vault, _log, path: '${directory.path}/${WebDavAccountService.fileName}'),
      _log,
      databasePath: '${directory.path}/${AppDatabase.fileName}',
    );
    opened.add(login);
    return login;
  }

  List<String> dataFiles() => [
    for (final file in laptop.listSync(recursive: true).whereType<File>())
      if (!file.path.endsWith(LoginService.lockSuffix)) file.path,
  ];

  Future<void> expectRefused(String path, String secret, String message) async {
    final login = loginIn(laptop);

    final result = await login.restore(path: path, secret: secret);

    expect(result.message, message);
    expect(login.isLoggedIn, isFalse);
    expect(dataFiles(), isEmpty);
    expect((await loginIn(laptop).restore(path: backupPath, secret: testPassword)).ok, isTrue);
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('carbonado_restore_test');
    final pc = Directory('${root.path}/pc')..createSync();
    laptop = Directory('${root.path}/laptop')..createSync();
    backupPath = '${root.path}/one.backup';

    final login = loginIn(pc);
    recoveryCode = (await login.createPassword(
      name: 'Ada',
      password: testPassword,
      confirmPassword: testPassword,
    )).data!;
    login.confirmRecoveryCodeSaved();
    login.store!.accounts.save(_checking);
    BackupService(login.store!, testVaultIn(pc), _log).save(backupPath);
    login.logout();
  });

  tearDown(() {
    for (final login in opened) {
      login.logout();
    }
    opened.clear();
    root.deleteSync(recursive: true);
  });

  test('the password of the backup opens the restored data, now and at the next login', () async {
    final login = loginIn(laptop);

    expect((await login.restore(path: backupPath, secret: testPassword)).ok, isTrue);
    expect(login.userName, 'Ada');
    expect(login.isAgent, isFalse);
    expect(login.store!.accounts.getById(_checking.id)!.name, _checking.name);
    final status = await BackupService(login.store!, testVaultIn(laptop), _log).status();
    expect(status.isBackedUp, isTrue);

    login.logout();
    expect((await login.loginWithPassword(testPassword)).ok, isTrue);
  });

  test('the recovery code restores the data and leaves the choice of a new password', () async {
    final login = loginIn(laptop);

    expect((await login.restore(path: backupPath, secret: recoveryCode)).ok, isTrue);
    expect(login.isLoggedIn, isFalse);

    final recovered = await login.recover(
      recoveryCode: recoveryCode,
      newPassword: _newPassword,
      confirmPassword: _newPassword,
    );
    expect(recovered.ok, isTrue);
    expect(login.confirmRecoveryCodeSaved().ok, isTrue);
    expect(login.store!.accounts.getById(_checking.id), isNotNull);
  });

  test('a wrong password writes nothing', () => expectRefused(backupPath, 'wrong horse', BackupStrings.secretWrong));

  test('a missing file writes nothing', () => expectRefused('${root.path}/none', testPassword, BackupStrings.readFailed));

  test('a file that is not a backup writes nothing', () {
    final path = '${root.path}/text.backup';
    File(path).writeAsStringSync('text');

    return expectRefused(path, testPassword, BackupStrings.fileInvalid);
  });

  test('a backup whose database does not open writes nothing', () {
    final backup = BackupFile.tryParse(File(backupPath).readAsBytesSync())!;
    final path = '${root.path}/damaged.backup';
    File(path).writeAsBytesSync(BackupFile(keys: backup.keys, database: Uint8List(backup.database.length)).encode());

    return expectRefused(path, testPassword, BackupStrings.fileInvalid);
  });

  test('a backup of a newer version writes nothing', () async {
    final backup = BackupFile.tryParse(File(backupPath).readAsBytesSync())!;
    final newer = Directory('${root.path}/newer')..createSync();
    backup.keys.forEach(KeyFolder('${newer.path}/${KeyFolder.name}').write);
    final key = (await testVaultIn(newer).unlock(testPassword)).data!;
    final database = File('${newer.path}/${AppDatabase.fileName}')..writeAsBytesSync(backup.database);
    (DatabaseEncryption.openKeyed(database.path, key)..userVersion = AppDatabase.schemaVersion + 1).close();
    final path = '${root.path}/newer.backup';
    File(path).writeAsBytesSync(BackupFile(keys: backup.keys, database: database.readAsBytesSync()).encode());

    await expectRefused(path, testPassword, VaultStrings.databaseNewer);
  });

  test('a device with data refuses the restore and keeps its data', () async {
    final login = loginIn(laptop);
    await login.createPassword(name: 'Bob', password: _newPassword, confirmPassword: _newPassword);
    login
      ..confirmRecoveryCodeSaved()
      ..logout();

    final result = await login.restore(path: backupPath, secret: testPassword);

    expect(result.code, OpErrorCode.notAllowed);
    expect(result.message, BackupStrings.dataExists);
    expect((await login.loginWithPassword(_newPassword)).ok, isTrue);
  });
}
