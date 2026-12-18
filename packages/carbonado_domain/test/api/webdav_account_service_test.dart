import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../sync/fake_webdav_server.dart';
import '../vault/test_vault.dart';

// ---------------------------------------------------------------------------
// WebDAV account service test suite
// ---------------------------------------------------------------------------

void main() {
  late FakeWebDavServer server;
  late Directory directory;
  late VaultService vault;
  late WebDavAccountService service;

  String accountPath() => '${directory.path}/${WebDavAccountService.fileName}';

  WebDavAccountService serviceOf(VaultService vault) =>
      WebDavAccountService(vault, const NullLogService(), path: accountPath());

  setUp(() async {
    server = await FakeWebDavServer.start();
    directory = await Directory.systemTemp.createTemp('webdav_account_test_');
    vault = await createTestVault(directory);
    service = serviceOf(vault);
  });

  tearDown(() async {
    await server.close();
    await directory.delete(recursive: true);
  });

  Future<OpResult<void>> save({String? url, String password = FakeWebDavServer.password}) =>
      service.save(url: url ?? server.url.toString(), user: FakeWebDavServer.user, password: password);

  test('saves a checked account and loads it back', () async {
    final result = await save();

    expect(result.ok, isTrue);
    final account = (await service.load())!;
    expect(account.url, server.url);
    expect(account.user, FakeWebDavServer.user);
    expect(account.password, FakeWebDavServer.password);
  });

  group('account file', () {
    test('keeps the login encrypted with the vault key', () async {
      await save();

      final content = File(accountPath()).readAsStringSync();
      expect(content, isNot(contains(FakeWebDavServer.user)));
      expect(content, isNot(contains(FakeWebDavServer.password)));
      expect(content, isNot(contains(server.url.toString())));
    });

    test('is not in the key folder', () async {
      await save();

      final keys = Directory('${directory.path}/${VaultService.folderName}');
      expect(
        keys.listSync().map((entry) => entry.uri.pathSegments.last),
        isNot(contains(WebDavAccountService.fileName)),
      );
    });

    test('loads nothing while the vault is locked', () async {
      await save();

      vault.lock();

      expect(await service.load(), isNull);
      expect(File(accountPath()).existsSync(), isTrue);
    });

    test('loads again after the vault is unlocked', () async {
      await save();
      vault.lock();

      await vault.unlock(testPassword);

      expect((await service.load())!.password, FakeWebDavServer.password);
    });

    test('refuses to save while the vault is locked', () async {
      vault.lock();

      final result = await save();

      expect(result.message, VaultStrings.locked);
      expect(File(accountPath()).existsSync(), isFalse);
    });

    test('another vault key cannot read it', () async {
      await save();
      final other = await createTestVault(await directory.createTemp('other_'));

      expect(await serviceOf(other).load(), isNull);
    });

    test('remove deletes the file', () async {
      await save();

      await service.remove();

      expect(File(accountPath()).existsSync(), isFalse);
    });
  });

  test('the check creates the root folder and leaves no file', () async {
    await save();

    expect(server.folders, contains(''));
    expect(server.files, isEmpty);
  });

  test('removes the account', () async {
    await save();

    await service.remove();

    expect(await service.load(), isNull);
  });

  test('a server that replaces a file it must keep is saved with a warning', () async {
    server.ignoreIfNoneMatch = true;

    final result = await save();

    expect(result.ok, isTrue);
    expect(result.warning, WebDavStrings.checkBeforeWrite);
    expect((await service.load())!.safeCreate, isFalse);
  });

  test('a server that refuses a second create keeps the safe create', () async {
    await save();

    expect((await service.load())!.safeCreate, isTrue);
  });

  test('refuses a wrong password', () async {
    final result = await save(password: 'wrong');

    expect(result.message, WebDavStrings.loginFailed);
    expect(await service.load(), isNull);
  });

  test('refuses an address that is not http or https', () async {
    for (final url in ['', 'cloud.example.com', 'ftp://cloud.example.com/dav']) {
      expect((await save(url: url)).message, WebDavStrings.urlInvalid, reason: url);
    }
  });

  test('refuses a server that cannot be reached', () async {
    final closed = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close(force: true);

    final result = await save(url: 'http://127.0.0.1:$port/dav/');

    expect(result.message, WebDavStrings.unreachable);
  });

  test('refuses a root whose parent folder is missing', () async {
    final result = await save(url: server.url.resolve('missing/carbonado/').toString());

    expect(result.message, WebDavStrings.requestFailed);
  });

  group('server certificate', () {
    const fingerprint =
        '38:94:19:29:77:9D:59:A7:5D:09:BD:60:F7:54:A6:09:4F:4D:17:A8:7D:79:C9:ED:D1:57:10:53:AB:79:C4:FC';
    late FakeWebDavServer secure;

    setUp(() async => secure = await FakeWebDavServer.startSecure());

    tearDown(() => secure.close());

    test('shows the fingerprint of a certificate the system does not trust', () async {
      expect(await service.untrustedCertificate(secure.url.toString()), fingerprint);
      expect(await service.untrustedCertificate(server.url.toString()), isNull);
    });

    test('refuses the server until its certificate is trusted', () async {
      final refused = await service.save(
        url: secure.url.toString(),
        user: FakeWebDavServer.user,
        password: FakeWebDavServer.password,
      );
      final saved = await service.save(
        url: secure.url.toString(),
        user: FakeWebDavServer.user,
        password: FakeWebDavServer.password,
        certificateSha256: fingerprint,
      );

      expect(refused.message, WebDavStrings.certificateUntrusted);
      expect(saved.ok, isTrue);
      expect((await service.load())!.certificateSha256, fingerprint);
    });

    test('refuses a certificate other than the trusted one', () async {
      final result = await service.save(
        url: secure.url.toString(),
        user: FakeWebDavServer.user,
        password: FakeWebDavServer.password,
        certificateSha256: fingerprint.replaceFirst('38', '39'),
      );

      expect(result.message, WebDavStrings.certificateUntrusted);
    });
  });
}
