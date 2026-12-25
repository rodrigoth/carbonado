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
  const catalog = AiCatalog();
  late AiProvider provider;
  late String body;
  late int status;
  late List<String?> authorizations;
  late List<String> paths;

  setUp(() async {
    status = HttpStatus.ok;
    authorizations = [];
    paths = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) {
        paths.add(request.uri.path);
        authorizations.add(request.headers.value(HttpHeaders.authorizationHeader));
        request.response
          ..statusCode = status
          ..write(body)
          ..close();
      });
    provider = AiProvider(id: 'id', name: 'Server', url: 'http://${server.address.host}:${server.port}/v1');
  });

  tearDown(() => server.close(force: true));

  test('lists each model once, sorted by name', () async {
    body = _list([
      {'id': 'small'},
      {'id': 'large'},
      {'id': 'small'},
    ]);

    expect(await catalog.download(provider, 'secret'), ['large', 'small']);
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
      {
        'id': 'openrouter-chat',
        'supported_parameters': ['tools', 'temperature'],
      },
      {
        'id': 'openrouter-image',
        'supported_parameters': ['temperature'],
      },
    ]);

    expect(await catalog.download(provider, 'secret'), ['mistral-chat', 'openrouter-chat', 'ovhcloud-chat']);
  });

  test('reads a list without a "data" field', () async {
    body = jsonEncode([
      {'id': 'model'},
    ]);

    expect(await catalog.download(provider, 'secret'), ['model']);
  });

  test('sends the key only when there is one', () async {
    body = _list([
      {'id': 'model'},
    ]);

    await catalog.download(provider, null);
    await catalog.download(provider, 'secret');

    expect(authorizations, [null, 'Bearer secret']);
    expect(paths, ['/v1/models', '/v1/models']);
  });

  test('refuses an unreadable or empty list', () async {
    for (final content in ['not json', '[]', '{}', _list([])]) {
      body = content;

      await expectLater(catalog.download(provider, 'secret'), throwsFormatException, reason: content);
    }
  });

  test('reports a refused key and a server error', () async {
    body = '';
    status = HttpStatus.unauthorized;
    await expectLater(catalog.download(provider, 'secret'), throwsA(isA<AiKeyRefusedException>()));

    status = HttpStatus.internalServerError;
    body = '{"error": {"message": "Model store\\n offline for secret"}}';
    await expectLater(
      catalog.download(provider, 'secret'),
      throwsA(isA<AiRequestException>().having((error) => error.reason, 'reason', 'Model store offline for ***')),
    );
  });
}

String _list(List<Map<String, Object>> models) => jsonEncode({'object': 'list', 'data': models});
