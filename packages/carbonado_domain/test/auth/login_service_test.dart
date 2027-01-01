import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/dto/key_slot.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_domain/vault/recovery_code.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../sync/fake_webdav_server.dart';
import '../vault/test_vault.dart';
import 'hold_lock.dart';

const _password = testPassword;
final _recoveryCodePattern = RegExp(r'^[A-Z2-9]{4}(-[A-Z2-9]{4}){5}$');
const _checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

void main() {
  late Directory directory;
  late VaultService vault;
  late LoginService login;
  final opened = <LoginService>[];

  String keysPath() => '${directory.path}/${VaultService.folderName}';
  String keysContent() => Directory(keysPath()).listSync().whereType<File>().map((f) => f.readAsStringSync()).join();
  String databasePath() => '${directory.path}/${AppDatabase.fileName}';

  LoginService newLogin() {
    vault = testVaultIn(directory);
    final created = LoginService(
      vault,
      WebDavAccountService(vault, const NullLogService(), path: '${directory.path}/${WebDavAccountService.fileName}'),
      const NullLogService(),
      databasePath: databasePath(),
    );
    opened.add(created);
    return created;
  }

  Future<Process> otherApp() async {
    final process = await Process.start(Platform.resolvedExecutable, [
      'test/auth/hold_lock.dart',
      '${databasePath()}${LoginService.lockSuffix}',
    ]);
    addTearDown(() async {
      await process.stdin.close();
      await process.exitCode;
    });
    return process;
  }

  Future<String> replyOf(Process process) =>
      process.stdout.transform(utf8.decoder).transform(const LineSplitter()).first;

  Future<String> createPassword() async =>
      (await login.createPassword(name: 'Ada', password: _password, confirmPassword: _password)).data!;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('carbonado_login_test');
    login = newLogin();
  });

  tearDown(() {
    for (final service in opened) {
      service.logout();
    }
    opened.clear();
    directory.deleteSync(recursive: true);
  });

  group('join', () {
    const newPassword = 'another horse';
    late FakeWebDavServer server;
    late VaultService source;
    late WebDavClient client;

    Future<void> join({String secret = _password}) async {
      final joined = await login.join(
        url: '${server.url}',
        user: FakeWebDavServer.user,
        appPassword: FakeWebDavServer.password,
        secret: secret,
      );
      expect(joined.ok, isTrue, reason: joined.message);
    }

    Set<String> unsentKeyFiles() => vault.keyFileMacs.difference(login.store!.sentKeyFiles);

    Future<void> changePassword() async {
      final changed = await vault.changePassword(
        currentPassword: _password,
        newPassword: newPassword,
        confirmPassword: newPassword,
      );
      expect(changed.ok, isTrue, reason: changed.message);
    }

    setUp(() async {
      server = await FakeWebDavServer.start();
      source = await createTestVault(Directory('${directory.path}/source')..createSync());
      client = WebDavClient(server.account());
      await client.createFolder('');
      await source.exchangeKeys(client);
    });

    tearDown(() async {
      client.close();
      await server.close();
    });

    test('the received key files do not count as changes to send', () async {
      await join();

      expect(vault.keyFileMacs, source.keyFileMacs);
      expect(unsentKeyFiles(), isEmpty);
    });

    test('a token revoked before joining the same server again stays revoked', () async {
      final token = await source.addAgentSlot('Agent');
      await source.exchangeKeys(client);
      await join();
      vault.removeAgentSlot(token.data!.id);
      login.logout();

      await join();

      expect(vault.agentSlots, isEmpty);
      expect(unsentKeyFiles(), hasLength(1));
      await vault.exchangeKeys(client);
      await source.exchangeKeys(client);
      expect(source.agentSlots, isEmpty);
    });

    test('a token created before joining the same server again is kept', () async {
      await join();
      await vault.addAgentSlot('Agent');

      await join();

      expect(vault.agentSlots, hasLength(1));
      expect(unsentKeyFiles(), hasLength(1));
    });

    test('a newer key file of the same server replaces the local one', () async {
      final token = await source.addAgentSlot('Agent');
      await source.exchangeKeys(client);
      await join();
      source.removeAgentSlot(token.data!.id);
      await source.exchangeKeys(client);

      await join();

      expect(vault.agentSlots, isEmpty);
      expect(unsentKeyFiles(), isEmpty);
    });

    test('the password used to join replaces a local one that is not sent', () async {
      await join();
      await changePassword();
      login.logout();

      await join();
      login.logout();

      expect((await login.loginWithPassword(newPassword)).ok, isFalse);
      expect((await login.loginWithPassword(_password)).ok, isTrue);
      expect(unsentKeyFiles(), isEmpty);
    });

    test('the password used to join replaces a local one saved in another key file', () async {
      final code = (await source.newRecoveryCode(_password)).data!;
      source.savePending();
      await source.exchangeKeys(client);
      await join();
      login.logout();
      for (final file in Directory(keysPath()).listSync().whereType<File>()) {
        if (file.readAsStringSync().contains(KeySlotType.password.name)) file.deleteSync();
      }
      final recovered = await login.recover(recoveryCode: code, newPassword: newPassword, confirmPassword: newPassword);
      expect(recovered.ok, isTrue, reason: recovered.message);
      login
        ..confirmRecoveryCodeSaved()
        ..logout();

      await join();
      await vault.exchangeKeys(client);
      await source.exchangeKeys(client);
      login.logout();

      expect((await login.loginWithPassword(newPassword)).ok, isFalse);
      expect((await login.loginWithPassword(_password)).ok, isTrue);
      expect((await source.unlock(_password)).ok, isTrue);
    });

    test('a join with a token keeps a local password that is not sent', () async {
      final token = await source.addAgentSlot('Agent');
      await source.exchangeKeys(client);
      await join();
      await changePassword();
      login.logout();

      await join(secret: token.data!.token);
      login.logout();

      expect((await login.loginWithPassword(newPassword)).ok, isTrue);
      expect(unsentKeyFiles(), hasLength(1));
    });

    test('a join with another master key replaces all the key files', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      await vault.addAgentSlot('Agent');

      await join();

      expect(vault.keyFileMacs, source.keyFileMacs);
      expect(Directory(keysPath()).listSync(), hasLength(source.keyFileMacs.length));
    });
  });

  group('demo', () {
    test('opens without a password and creates no file', () {
      login.openDemo();

      expect(login.isLoggedIn, isTrue);
      expect(login.isDemo, isTrue);
      expect(AccountService(login.store!, const NullLogService()).list(), isNotEmpty);
      expect(directory.listSync(recursive: true), isEmpty);

      login.logout();
      expect(login.isLoggedIn, isFalse);
      expect(login.isDemo, isFalse);
      expect(directory.listSync(recursive: true), isEmpty);
    });

    test('a new demo starts with fresh data', () {
      login.openDemo();
      final accounts = AccountService(login.store!, const NullLogService());
      final count = accounts.list().length;
      accounts.create(name: 'Mine', startDate: '2026-01-01');
      login
        ..logout()
        ..openDemo();

      expect(AccountService(login.store!, const NullLogService()).list(), hasLength(count));
    });

    test('discarding the changes of the session keeps the sample data', () {
      login.openDemo();
      final accounts = AccountService(login.store!, const NullLogService());
      final count = accounts.list().length;
      accounts.create(name: 'Mine', startDate: '2026-01-01');

      expect(HistoryService(login.store!, const NullLogService()).discard().data, 1);
      expect(accounts.list(), hasLength(count));
    });

    test('a login that ends after the demo opened does not open the user data', () async {
      await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();

      final pending = login.loginWithPassword(_password);
      login.openDemo();
      final demoStore = login.store;

      expect((await pending).message, VaultStrings.notInDemo);
      expect(login.store, same(demoStore));
    });

    test('does not replace an open session', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      final store = login.store;
      login.openDemo();

      expect(login.store, same(store));
      expect(login.isDemo, isFalse);
    });

    test('refuses the password, the recovery code and a join, and keeps the user data', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      login.store!.accounts.save(_checking);
      login.logout();
      final keys = keysContent();

      login.openDemo();
      final password = await login.changePassword(
        currentPassword: _password,
        newPassword: 'another long password',
        confirmPassword: 'another long password',
      );
      final code = await login.newRecoveryCode(_password);
      final join = await login.join(url: 'https://nas/carbonado', user: 'ada', appPassword: 'app', secret: _password);
      expect([password.message, code.message, join.message], everyElement(VaultStrings.notInDemo));
      login.logout();

      expect(keysContent(), keys);
      expect((await login.loginWithPassword(_password)).ok, isTrue);
      expect(login.isDemo, isFalse);
      expect(login.store!.accounts.getAll().map((account) => account.name), ['Checking']);
    });
  });

  group('first run', () {
    test('only the session that created the password has a new user', () async {
      expect(login.isNewUser, isFalse);

      final code = await createPassword();
      login.confirmRecoveryCodeSaved();
      expect(login.isNewUser, isTrue);

      login.logout();
      await login.loginWithPassword(_password);
      expect(login.isNewUser, isFalse);

      login.logout();
      await login.recover(recoveryCode: code, newPassword: 'new password', confirmPassword: 'new password');
      login.confirmRecoveryCodeSaved();
      expect(login.isLoggedIn, isTrue);
      expect(login.isNewUser, isFalse);
    });

    test('a refused password does not make a new user', () async {
      await login.createPassword(name: 'Ada', password: _password, confirmPassword: 'other');

      expect(login.isNewUser, isFalse);
    });

    test('a confirm while another app has the data open writes no key file', () async {
      await createPassword();
      final other = await otherApp();
      expect(await replyOf(other), lockedReply);

      final result = login.confirmRecoveryCodeSaved();

      expect(result.message, VaultStrings.databaseInUse);
      expect(Directory(keysPath()).existsSync(), isFalse);
    });

    test('a confirm works again after the other app closes', () async {
      await createPassword();
      final other = await otherApp();
      expect(await replyOf(other), lockedReply);
      login.confirmRecoveryCodeSaved();
      await other.stdin.close();
      await other.exitCode;

      final result = login.confirmRecoveryCodeSaved();

      expect(result.ok, isTrue);
      expect(login.isLoggedIn, isTrue);
    });

    test('returns a recovery code and writes nothing yet', () async {
      final code = await createPassword();

      expect(code, matches(_recoveryCodePattern));
      expect(login.hasPassword, isFalse);
      expect(login.isLoggedIn, isFalse);
    });

    test('writes the key file and logs in once the recovery code is saved', () async {
      await createPassword();

      final result = login.confirmRecoveryCodeSaved();

      expect(result.ok, isTrue);
      expect(login.hasPassword, isTrue);
      expect(login.userName, 'Ada');
      expect(login.isLoggedIn, isTrue);
      expect(login.isAgent, isFalse);
    });

    test('starts over when the app closes before the recovery code is saved', () async {
      await createPassword();

      final restarted = newLogin();

      expect(restarted.hasPassword, isFalse);
      expect(restarted.confirmRecoveryCodeSaved().ok, isFalse);
    });

    test('does not store the password or the recovery code', () async {
      final code = await createPassword();
      login.confirmRecoveryCodeSaved();

      final content = keysContent();

      expect(content, isNot(contains(_password)));
      expect(content, isNot(contains(code)));
    });

    final invalid = {
      'an empty name': ('  ', _password, _password),
      'a short password': ('Ada', 'short', 'short'),
      'a different confirmation': ('Ada', _password, '$_password!'),
    };
    for (final MapEntry(key: label, value: (name, password, confirm)) in invalid.entries) {
      test('rejects $label', () async {
        final result = await login.createPassword(name: name, password: password, confirmPassword: confirm);

        expect(result.ok, isFalse);
        expect(result.code, OpErrorCode.invalidValue);
        expect(login.hasPassword, isFalse);
      });
    }

    test('rejects a second password', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();

      final result = await login.createPassword(name: 'Bob', password: _password, confirmPassword: _password);

      expect(result.ok, isFalse);
      expect(result.message, VaultStrings.exists);
    });
  });

  group('password login', () {
    setUp(() async {
      await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();
      login = newLogin();
    });

    test('logs in with the right password', () async {
      final result = await login.loginWithPassword(_password);

      expect(result.ok, isTrue);
      expect(login.isLoggedIn, isTrue);
      expect(login.isAgent, isFalse);
    });

    test('rejects a wrong password', () async {
      final result = await login.loginWithPassword('wrong password');

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.notAllowed);
      expect(result.message, LoginStrings.passwordWrong);
      expect(login.isLoggedIn, isFalse);
    });

    test('reports missing keys', () async {
      Directory(keysPath()).deleteSync(recursive: true);

      final result = await newLogin().loginWithPassword(_password);

      expect(result.ok, isFalse);
      expect(result.message, VaultStrings.missing);
    });

    test('ignores a damaged key file', () async {
      File('${keysPath()}/damaged.json').writeAsStringSync('not json');

      final result = await newLogin().loginWithPassword(_password);

      expect(result.ok, isTrue);
    });
  });

  group('one app at a time', () {
    setUp(() async {
      await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();
    });

    test('refuses a login while another app has the data open', () async {
      final other = await otherApp();
      expect(await replyOf(other), lockedReply);

      final result = await login.loginWithPassword(_password);

      expect(result.code, OpErrorCode.objectInUse);
      expect(result.message, VaultStrings.databaseInUse);
      expect(login.isLoggedIn, isFalse);
    });

    test('logs in after the other app closes', () async {
      final other = await otherApp();
      expect(await replyOf(other), lockedReply);
      await other.stdin.close();
      await other.exitCode;

      final result = await login.loginWithPassword(_password);

      expect(result.ok, isTrue);
    });

    test('another app cannot open the data while logged in', () async {
      await login.loginWithPassword(_password);

      final other = await otherApp();

      expect(await replyOf(other), busyReply);
    });

    test('another app can open the data after logout', () async {
      await login.loginWithPassword(_password);
      login.logout();

      final other = await otherApp();

      expect(await replyOf(other), lockedReply);
    });
  });

  group('recovery', () {
    late String code;

    setUp(() async {
      code = await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();
      login = newLogin();
    });

    test('sets a new password with the recovery code', () async {
      final result = await login.recover(
        recoveryCode: code.toLowerCase().replaceAll('-', ' '),
        newPassword: 'new password',
        confirmPassword: 'new password',
      );
      login
        ..confirmRecoveryCodeSaved()
        ..logout();

      expect(result.ok, isTrue);
      expect(result.data, matches(_recoveryCodePattern));
      expect(result.data, isNot(code));
      expect((await newLogin().loginWithPassword('new password')).ok, isTrue);
      expect((await newLogin().loginWithPassword(_password)).ok, isFalse);
      expect(newLogin().userName, 'Ada');
    });

    test('keeps the old password when the app closes before the new code is saved', () async {
      await login.recover(recoveryCode: code, newPassword: 'new password', confirmPassword: 'new password');

      expect((await newLogin().loginWithPassword(_password)).ok, isTrue);
      expect((await newLogin().loginWithPassword('new password')).ok, isFalse);
    });

    test('replaces the used recovery code', () async {
      await login.recover(recoveryCode: code, newPassword: 'new password', confirmPassword: 'new password');
      login.confirmRecoveryCodeSaved();

      final result = await newLogin().recover(
        recoveryCode: code,
        newPassword: 'other password',
        confirmPassword: 'other password',
      );

      expect(result.ok, isFalse);
      expect(result.message, LoginStrings.recoveryCodeWrong);
    });

    test('rejects a wrong recovery code', () async {
      final result = await login.recover(
        recoveryCode: 'AAAA-AAAA-AAAA-AAAA-AAAA-AAAA',
        newPassword: 'new password',
        confirmPassword: 'new password',
      );

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.notAllowed);
      expect(login.isLoggedIn, isFalse);
    });
  });

  group('new recovery code', () {
    late String code;

    setUp(() async {
      code = await createPassword();
      login.confirmRecoveryCodeSaved();
    });

    Future<OpResult<String>> recoverWith(String recoveryCode) =>
        newLogin().recover(recoveryCode: recoveryCode, newPassword: 'new password', confirmPassword: 'new password');

    test('replaces the recovery code after the current password', () async {
      final made = await login.newRecoveryCode(_password);
      final saved = login.saveNewRecoveryCode();

      expect(made.data, matches(_recoveryCodePattern));
      expect(made.data, isNot(code));
      expect(saved.ok, isTrue);
      expect((await recoverWith(code)).message, LoginStrings.recoveryCodeWrong);
      expect((await recoverWith(made.data!)).ok, isTrue);
    });

    test('keeps the old code until the new one is saved', () async {
      await login.newRecoveryCode(_password);

      expect((await recoverWith(code)).ok, isTrue);
    });

    test('rejects a wrong current password', () async {
      final made = await login.newRecoveryCode('wrong password');

      expect(made.code, OpErrorCode.notAllowed);
      expect(made.message, LoginStrings.passwordWrong);
      expect(login.saveNewRecoveryCode().ok, isFalse);
    });

    test('shows when the recovery code was made', () async {
      final first = login.recoveryCreatedMs;
      await login.newRecoveryCode(_password);
      login.saveNewRecoveryCode();

      expect(first, isNotNull);
      expect(login.recoveryCreatedMs, greaterThanOrEqualTo(first!));
    });

    test('the last characters of the code confirm it', () {
      final last = code.substring(code.length - RecoveryCode.confirmLength);

      expect(RecoveryCode.confirms(code, last.toLowerCase()), isTrue);
      expect(RecoveryCode.confirms(code, '${last}A'), isFalse);
      expect(RecoveryCode.confirms(code, ''), isFalse);
    });
  });

  group('missing password file', () {
    late String code;
    late File passwordFile;
    late String passwordContent;

    setUp(() async {
      code = await createPassword();
      login.confirmRecoveryCodeSaved();
      login.store!.accounts.save(_checking);
      login.logout();
      passwordFile = Directory(keysPath()).listSync().whereType<File>().firstWhere(
        (file) => (jsonDecode(file.readAsStringSync()) as Map)['slot']?['type'] == KeySlotType.password.name,
      );
      passwordContent = passwordFile.readAsStringSync();
      passwordFile.deleteSync();
      login = newLogin();
    });

    Future<String> createOverTheData() async {
      final created = await vault.create(name: 'Ada', password: 'other password', confirmPassword: 'other password');
      vault.savePending();
      return created.data!;
    }

    Future<OpResult<void>> recoverAndSave(String recoveryCode) async {
      final recovering = newLogin();
      final recovered = await recovering.recover(
        recoveryCode: recoveryCode,
        newPassword: 'new password',
        confirmPassword: 'new password',
      );
      if (!recovered.ok) return recovered;
      final opened = recovering.confirmRecoveryCodeSaved();
      recovering.logout();
      return opened;
    }

    test('sees the data without a password', () {
      expect(login.hasPassword, isFalse);
      expect(login.hasData, isTrue);
    });

    test('refuses a new password over the data', () async {
      final keys = keysContent();

      final result = await login.createPassword(name: 'Ada', password: _password, confirmPassword: _password);

      expect(result.code, OpErrorCode.notAllowed);
      expect(result.message, VaultStrings.dataExists);
      expect(keysContent(), keys);
    });

    test('the recovery code writes a new password file and opens the data', () async {
      final result = await login.recover(
        recoveryCode: code,
        newPassword: 'new password',
        confirmPassword: 'new password',
        name: 'Ada',
      );
      final opened = login.confirmRecoveryCodeSaved();

      expect(result.ok, isTrue);
      expect(opened.ok, isTrue);
      expect(login.store!.accounts.getById(_checking.id)?.name, _checking.name);
      login.logout();
      final next = newLogin();
      expect(next.userName, 'Ada');
      expect((await next.loginWithPassword('new password')).ok, isTrue);
    });

    test('the first recovery code still works after a password was created over the data', () async {
      await createOverTheData();

      final recovering = newLogin();
      final result = await recovering.recover(
        recoveryCode: code,
        newPassword: 'new password',
        confirmPassword: 'new password',
      );
      final opened = recovering.confirmRecoveryCodeSaved();
      recovering.logout();

      expect(result.ok, isTrue);
      expect(opened.ok, isTrue);
      expect((await newLogin().loginWithPassword('other password')).ok, isFalse);
      final next = newLogin();
      expect((await next.loginWithPassword('new password')).ok, isTrue);
      expect(next.store!.accounts.getById(_checking.id)?.name, _checking.name);
    });

    test('a recovery code of other data is refused and keeps the key files of the data', () async {
      final otherCode = await createOverTheData();

      final refused = await recoverAndSave(otherCode);

      expect(refused.message, VaultStrings.recoveryOtherData);
      expect((await recoverAndSave(code)).ok, isTrue);
    });

    test('an old password file that comes back does not unlock', () async {
      expect((await recoverAndSave(code)).ok, isTrue);
      passwordFile.writeAsStringSync(passwordContent);

      expect((await newLogin().loginWithPassword(_password)).ok, isFalse);
      expect((await newLogin().loginWithPassword('new password')).ok, isTrue);
    });

    test('the first password still works when a newer password file exists', () async {
      await createOverTheData();
      passwordFile.writeAsStringSync(passwordContent);

      final next = newLogin();
      final result = await next.loginWithPassword(_password);
      final changed = await next.changePassword(
        currentPassword: _password,
        newPassword: 'new password',
        confirmPassword: 'new password',
      );

      expect(result.ok, isTrue);
      expect(next.store!.accounts.getById(_checking.id)?.name, _checking.name);
      expect(changed.ok, isTrue);
    });
  });

  group('encrypted data', () {
    test('creates an encrypted database when the recovery code is saved', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();

      expect(login.store, isNotNull);
      expect(File(databasePath()).existsSync(), isTrue);
    });

    test('opens the same data after a new login', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      final deviceId = login.store!.deviceId;
      login.logout();

      final again = newLogin();
      await again.loginWithPassword(_password);

      expect(again.store!.deviceId, deviceId);
    });

    test('from a newer version is refused', () async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      login.store!.database.db.userVersion = AppDatabase.schemaVersion + 1;
      login.logout();

      final again = newLogin();
      final result = await again.loginWithPassword(_password);

      expect(result.ok, isFalse);
      expect(result.message, VaultStrings.databaseNewer);
      expect(again.isLoggedIn, isFalse);
    });

    test('cannot be read without the key', () async {
      await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();

      final raw = sqlite3.open(databasePath());
      addTearDown(raw.close);

      expect(() => raw.select('SELECT count(*) FROM sqlite_master'), throwsA(isA<SqliteException>()));
    });

    test('logout closes the store', () async {
      await createPassword();
      login
        ..confirmRecoveryCodeSaved()
        ..logout();

      expect(login.store, isNull);
      expect(login.isLoggedIn, isFalse);
      expect(login.isAgent, isFalse);
    });
  });

  group('agent tokens', () {
    late AgentTokenService tokens;

    setUp(() async {
      await createPassword();
      login.confirmRecoveryCodeSaved();
      tokens = AgentTokenService(vault, const NullLogService());
    });

    test('a token logs in as an agent and opens the data', () async {
      final token = (await tokens.create('assistant')).data!.token;
      login.logout();

      final agent = newLogin();
      final result = await agent.loginWithToken(token);

      expect(result.ok, isTrue);
      expect(agent.isAgent, isTrue);
      expect(agent.store, isNotNull);
    });

    test('lists tokens by name without the secret', () async {
      final created = (await tokens.create('assistant')).data!;

      final listed = tokens.list().data!.single;
      final content = keysContent();

      expect(listed.id, created.id);
      expect(listed.name, 'assistant');
      expect(created.token, startsWith(VaultService.agentTokenPrefix));
      expect(content, isNot(contains(created.token.split('.').last)));
    });

    test('rejects an unknown token', () async {
      final result = await newLogin().loginWithToken('${VaultService.agentTokenPrefix}unknown.secret');

      expect(result.ok, isFalse);
      expect(result.message, LoginStrings.tokenInvalid);
    });

    test('rejects a token with a wrong secret', () async {
      final created = (await tokens.create('assistant')).data!;

      final result = await newLogin().loginWithToken('${VaultService.agentTokenPrefix}${created.id}.wrong');

      expect(result.ok, isFalse);
      expect(result.message, LoginStrings.tokenInvalid);
    });

    test('rejects a revoked token', () async {
      final created = (await tokens.create('assistant')).data!;
      tokens.revoke(created.id);

      final result = await newLogin().loginWithToken(created.token);

      expect(result.ok, isFalse);
      expect(tokens.list().data, isEmpty);
    });

    test('rejects an empty name', () async {
      final result = await tokens.create('  ');

      expect(result.ok, isFalse);
      expect(result.message, AgentTokenStrings.nameRequired);
    });

    test('reports an unknown id on revoke', () {
      final result = tokens.revoke('missing');

      expect(result.ok, isFalse);
      expect(result.code, OpErrorCode.notFound);
    });

    test('cannot create a token while locked', () async {
      login.logout();

      final result = await tokens.create('assistant');

      expect(result.ok, isFalse);
      expect(result.message, VaultStrings.locked);
    });
  });
}
