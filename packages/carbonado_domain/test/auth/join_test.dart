import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../sync/fake_webdav_server.dart';
import '../vault/test_vault.dart';
import 'hold_lock.dart';

// ---------------------------------------------------------------------------
// Key files on the server and join test suite
// ---------------------------------------------------------------------------

const log = NullLogService();
const otherPassword = 'other password';
const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

class Machine {
  final Directory dir;
  final VaultService vault;
  final LoginService login;

  Machine(this.dir, this.vault, this.login);

  WebDavAccountService get accounts =>
      WebDavAccountService(vault, log, path: '${dir.path}/${WebDavAccountService.fileName}');

  AgentTokenService get tokens => AgentTokenService(vault, log);

  Future<OpResult<SyncReport>> sync() => SyncService(login.store!, vault, accounts, log).run();
}

void main() {
  late FakeWebDavServer server;
  late Directory root;
  final machines = <Machine>[];

  Future<Machine> machine() async {
    final dir = await root.createTemp('machine_');
    final vault = testVaultIn(dir);
    final login = LoginService(
      vault,
      WebDavAccountService(vault, log, path: '${dir.path}/${WebDavAccountService.fileName}'),
      log,
      databasePath: '${dir.path}/${AppDatabase.fileName}',
    );
    final created = Machine(dir, vault, login);
    machines.add(created);
    return created;
  }

  Machine reopened(Machine device) {
    final vault = testVaultIn(device.dir);
    final login = LoginService(
      vault,
      WebDavAccountService(vault, log, path: '${device.dir.path}/${WebDavAccountService.fileName}'),
      log,
      databasePath: '${device.dir.path}/${AppDatabase.fileName}',
    );
    final again = Machine(device.dir, vault, login);
    machines.add(again);
    return again;
  }

  Future<Machine> firstDevice({String password = testPassword}) async {
    final pc = await machine();
    await pc.login.createPassword(name: 'Ada', password: password, confirmPassword: password);
    pc.login.confirmRecoveryCodeSaved();
    return pc;
  }

  Future<OpResult<void>> join(Machine device, String secret) => device.login.join(
    url: server.url.toString(),
    user: FakeWebDavServer.user,
    appPassword: FakeWebDavServer.password,
    secret: secret,
  );

  Future<Machine> sharedPc() async {
    final pc = await firstDevice();
    await pc.accounts.save(
      url: server.url.toString(),
      user: FakeWebDavServer.user,
      password: FakeWebDavServer.password,
    );
    pc.login.store!.accounts.save(checking);
    await pc.sync();
    return pc;
  }

  setUp(() async {
    server = await FakeWebDavServer.start();
    root = await Directory.systemTemp.createTemp('join_test_');
  });

  tearDown(() async {
    for (final device in machines) {
      device.login.logout();
    }
    machines.clear();
    await server.close();
    await root.delete(recursive: true);
  });

  group('key files on the server', () {
    test('the first sync uploads the key files', () async {
      final pc = await sharedPc();

      final local = Directory('${pc.dir.path}/${VaultService.folderName}').listSync();
      expect(server.files.keys.where((path) => path.startsWith('keys/')), hasLength(local.length));
    });

    test('a new token and its revoke reach the other device', () async {
      final pc = await sharedPc();
      final laptop = await machine();
      await join(laptop, testPassword);

      final token = (await pc.tokens.create('server')).data!;
      await pc.sync();
      await laptop.sync();
      expect(laptop.vault.agentSlots.map((slot) => slot.id), [token.id]);

      pc.tokens.revoke(token.id);
      await pc.sync();
      await laptop.sync();
      expect(laptop.vault.agentSlots, isEmpty);
    });

    test('a new recovery code reaches the other device', () async {
      final pc = await sharedPc();
      final laptop = await machine();
      await join(laptop, testPassword);

      final code = (await pc.login.newRecoveryCode(testPassword)).data!;
      pc.login.saveNewRecoveryCode();
      await pc.sync();
      await laptop.sync();
      laptop.login.logout();

      final recovered = await laptop.login.recover(
        recoveryCode: code,
        newPassword: otherPassword,
        confirmPassword: otherPassword,
      );
      expect(recovered.ok, isTrue);
    });

    test('a server folder of another master key is refused', () async {
      await sharedPc();
      final other = await firstDevice(password: otherPassword);
      await other.accounts.save(
        url: server.url.toString(),
        user: FakeWebDavServer.user,
        password: FakeWebDavServer.password,
      );

      final result = await other.sync();

      expect(result.code, OpErrorCode.otherKey);
      expect(result.message, SyncStrings.otherKey);
    });
  });

  group('join', () {
    test('a new device joins with the password and gets the data', () async {
      await sharedPc();
      final laptop = await machine();

      final joined = await join(laptop, testPassword);
      await laptop.sync();

      expect(joined.ok, isTrue);
      expect(laptop.login.isAgent, isFalse);
      expect(await laptop.accounts.load(), isNotNull);
      expect(laptop.login.store!.accounts.getById('acc_1')!.name, 'Checking');
      laptop.login.logout();
      expect((await laptop.login.loginWithPassword(testPassword)).ok, isTrue);
    });

    test('a device that lost its key files joins again and keeps its data', () async {
      final pc = await sharedPc();
      pc.login.logout();
      Directory('${pc.dir.path}/${VaultService.folderName}').deleteSync(recursive: true);
      final again = reopened(pc);

      final joined = await join(again, testPassword);

      expect(joined.ok, isTrue);
      expect(again.login.store!.accounts.getById('acc_1')!.name, 'Checking');
    });

    test('a device joins with an agent token', () async {
      final pc = await sharedPc();
      final token = (await pc.tokens.create('server')).data!;
      await pc.sync();
      final agent = await machine();

      final joined = await join(agent, token.token);

      expect(joined.ok, isTrue);
      expect(agent.login.isAgent, isTrue);
    });

    test('a wrong password is refused and the account is not saved', () async {
      await sharedPc();
      final laptop = await machine();

      final joined = await join(laptop, 'wrong password');

      expect(joined.message, LoginStrings.passwordWrong);
      expect(laptop.login.isLoggedIn, isFalse);
      expect(await laptop.accounts.load(), isNull);
    });

    test('an empty server is refused', () async {
      final laptop = await machine();

      final joined = await join(laptop, testPassword);

      expect(joined.message, VaultStrings.noSharedKeys);
    });

    test('data locked with another key is refused while logged out', () async {
      await sharedPc();
      final laptop = await firstDevice(password: otherPassword);
      laptop.login.logout();

      final joined = await join(laptop, testPassword);

      expect(joined.message, VaultStrings.dataOtherKey);
    });

    test('a logged in device switches to the shared key and keeps its data', () async {
      final pc = await sharedPc();
      final laptop = await firstDevice(password: otherPassword);
      laptop.login.store!.accounts.save(checking.copyWith(id: 'acc_2', name: 'Laptop'));

      final joined = await join(laptop, testPassword);
      await laptop.sync();
      await pc.sync();

      expect(joined.ok, isTrue);
      expect(pc.login.store!.accounts.getById('acc_2')!.name, 'Laptop');
      expect(laptop.login.store!.accounts.getById('acc_1')!.name, 'Checking');
      laptop.login.logout();
      expect((await laptop.login.loginWithPassword(otherPassword)).ok, isFalse);
      expect((await laptop.login.loginWithPassword(testPassword)).ok, isTrue);
    });
  });

  group('one app at a time', () {
    test('a join while another app has the data open leaves the key files alone', () async {
      await sharedPc();
      final laptop = await machine();
      await join(laptop, testPassword);
      final token = (await laptop.tokens.create('local agent')).data!;
      laptop.login.logout();
      final other = await Process.start(Platform.resolvedExecutable, [
        'test/auth/hold_lock.dart',
        '${laptop.dir.path}/${AppDatabase.fileName}${LoginService.lockSuffix}',
      ]);
      addTearDown(() async {
        await other.stdin.close();
        await other.exitCode;
      });
      expect(await other.stdout.transform(utf8.decoder).transform(const LineSplitter()).first, lockedReply);

      final result = await join(laptop, testPassword);

      expect(result.message, VaultStrings.databaseInUse);
      expect(laptop.vault.agentSlots.map((slot) => slot.id), [token.id]);
    });
  });

  group('agent tokens', () {
    test('a token revoked on this device is refused', () async {
      final pc = await sharedPc();
      final laptop = await machine();
      await join(laptop, testPassword);
      final token = (await pc.tokens.create('agent')).data!;
      await pc.sync();
      await laptop.sync();
      laptop.tokens.revoke(token.id);
      laptop.login.logout();

      final result = await laptop.login.loginWithToken(token.token);

      expect(result.message, LoginStrings.tokenInvalid);
    });
  });
}
