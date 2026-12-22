import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_catalog.dart';
import 'package:carbonado_domain/ai/ai_http.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// AI catalog test suite
// ---------------------------------------------------------------------------

void main() {
  late HttpServer server;
  late AiCatalog catalog;
  late String body;
  late int status;
  late List<String?> authorizations;

  setUp(() async {
    status = HttpStatus.ok;
    authorizations = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) {
        authorizations.add(request.headers.value(HttpHeaders.authorizationHeader));
        request.response
          ..statusCode = status
          ..write(body)
          ..close();
      });
    catalog = AiCatalog(url: Uri.parse('http://${server.address.host}:${server.port}/'));
  });

  tearDown(() => server.close(force: true));

  test('lists each model once, sorted by name', () async {
    body = _list([
      {'id': 'small'},
      {'id': 'large'},
      {'id': 'small'},
    ]);

    expect(await catalog.download(AiProvider.scaleway, 'secret'), ['large', 'small']);
  });

  test('leaves out the models that cannot write text or use lookups', () async {
    body = _list([
      {'id': 'ovhcloud-chat', 'max_completion_tokens': 1024},
      {'id': 'ovhcloud-speech', 'max_completion_tokens': 0},
      {
        'id': 'mistral-chat',
        'capabilities': {'function_calling': true},
      },
      {
        'id': 'mistral-embedding',
        'capabilities': {'function_calling': false},
      },
    ]);

    expect(await catalog.download(AiProvider.mistral, 'secret'), ['mistral-chat', 'ovhcloud-chat']);
  });

  test('sends the key only when there is one', () async {
    body = _list([
      {'id': 'model'},
    ]);

    await catalog.download(AiProvider.ovhcloud, null);
    await catalog.download(AiProvider.ovhcloud, 'secret');

    expect(authorizations, [null, 'Bearer secret']);
  });

  test('refuses an unreadable or empty list', () async {
    for (final content in ['not json', '[]', '{}', _list([])]) {
      body = content;

      await expectLater(catalog.download(AiProvider.mistral, 'secret'), throwsFormatException, reason: content);
    }
  });

  test('reports a refused key and a server error', () async {
    body = '';
    status = HttpStatus.unauthorized;
    await expectLater(catalog.download(AiProvider.mistral, 'secret'), throwsA(isA<AiKeyRefusedException>()));

    status = HttpStatus.internalServerError;
    await expectLater(catalog.download(AiProvider.mistral, 'secret'), throwsA(isA<HttpException>()));
  });
}

String _list(List<Map<String, Object>> models) => jsonEncode({'object': 'list', 'data': models});
