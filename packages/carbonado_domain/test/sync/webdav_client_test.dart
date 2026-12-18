import 'dart:convert';

import 'package:test/test.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';

import 'fake_webdav_server.dart';

// ---------------------------------------------------------------------------
// WebDAV client test suite
// ---------------------------------------------------------------------------

void main() {
  late FakeWebDavServer server;
  late WebDavClient client;

  setUp(() async {
    server = await FakeWebDavServer.start();
    client = WebDavClient(server.account());
    await client.createFolder('');
  });

  tearDown(() async {
    client.close();
    await server.close();
  });

  test('uploads, downloads and deletes a file', () async {
    await client.createFolder('heads');

    expect(await client.put('heads/pc.1.abc', utf8.encode('head')), isTrue);
    expect(utf8.decode((await client.get('heads/pc.1.abc'))!), 'head');

    await client.delete('heads/pc.1.abc');
    expect(await client.get('heads/pc.1.abc'), isNull);
  });

  test('lists the names in a folder', () async {
    await client.createFolder('keys');
    await client.createFolder('keys/old');
    await client.put('keys/a b.json', const [1]);
    await client.put('keys/c&d.json', const [2]);

    expect(await client.list('keys'), unorderedEquals(['a b.json', 'c&d.json', 'old']));
  });

  test('a missing folder lists nothing and a missing file is null', () async {
    expect(await client.list('blocks'), isEmpty);
    expect(await client.get('blocks/pc/0/1.blk'), isNull);
  });

  test('deleting a missing file and creating an existing folder are fine', () async {
    await client.delete('nothing');
    await client.createFolder('blocks');
    await client.createFolder('blocks');

    expect(server.folders, contains('blocks'));
  });

  test('a second write of a new file is refused and keeps the first', () async {
    expect(await client.put('one.blk', const [1], onlyNew: true), isTrue);
    expect(await client.put('one.blk', const [2], onlyNew: true), isFalse);

    expect(await client.get('one.blk'), [1]);
  });

  test('a plain write replaces the file', () async {
    await client.put('key.json', const [1]);
    await client.put('key.json', const [2]);

    expect(await client.get('key.json'), [2]);
  });

  test('a wrong password is reported as unauthorized', () async {
    final wrong = WebDavClient(server.account(password: 'wrong'));
    addTearDown(wrong.close);

    await expectLater(
      wrong.list(''),
      throwsA(isA<WebDavException>().having((error) => error.isUnauthorized, 'isUnauthorized', isTrue)),
    );
  });

  test('an unexpected status is an error', () async {
    await expectLater(
      client.put('missing/folder.blk', const [1]),
      throwsA(isA<WebDavException>().having((error) => error.statusCode, 'statusCode', 409)),
    );
  });

  test('a slow server times out', () async {
    final slow = WebDavClient(server.account(), timeout: const Duration(milliseconds: 100));
    addTearDown(slow.close);
    server.delay = const Duration(seconds: 1);

    await expectLater(
      slow.get('one.blk'),
      throwsA(isA<WebDavException>().having((error) => error.statusCode, 'statusCode', isNull)),
    );
  });
}
