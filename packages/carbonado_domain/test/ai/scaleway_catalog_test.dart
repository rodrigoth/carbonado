import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/ai/scaleway_catalog.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// Scaleway catalog test suite
// ---------------------------------------------------------------------------

void main() {
  late HttpServer server;
  late ScalewayCatalog catalog;
  late String body;
  late int status;

  setUp(() async {
    status = HttpStatus.ok;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) {
        request.response
          ..statusCode = status
          ..write(body)
          ..close();
      });
    catalog = ScalewayCatalog(url: Uri.parse('http://${server.address.host}:${server.port}/'));
  });

  tearDown(() => server.close(force: true));

  test('converts the prices to euros per million tokens', () async {
    body = _catalog([
      ..._model('small', inputNanos: 150000, outputNanos: 75000),
      ..._model('large', inputUnits: 1, inputNanos: 500000000, outputNanos: 7500000),
    ]);

    final models = await catalog.download();

    expect(models.map((model) => model.id), ['large', 'small']);
    expect(models.first.inputPrice, 1500);
    expect(models.first.outputPrice, 7.5);
    expect(models.last.inputPrice, 0.15);
    expect(models.last.outputPrice, 0.075);
  });

  test('keeps only current chat models with realtime prices', () async {
    body = _catalog([
      ..._model('kept'),
      ..._model('ended', status: 'end_of_life'),
      ..._model('retired', status: 'retired'),
      ..._model('batch', mode: 'batch'),
      ..._model('embedding', task: 'embeddings'),
      _product('no-output', tokenType: 'input_token'),
      {'product': 'no-price', 'status': 'general_availability'},
    ]);

    expect((await catalog.download()).map((model) => model.id), ['kept']);
  });

  test('ignores the batch prices of a model', () async {
    body = _catalog([
      ..._model('model'),
      ..._model('model', mode: 'batch', inputNanos: 1, outputNanos: 1),
    ]);

    final model = (await catalog.download()).single;

    expect(model.inputPrice, 1);
    expect(model.outputPrice, 1);
  });

  test('reads the cached input price when there is one', () async {
    body = _catalog([
      ..._model('cached'),
      _product('cached', tokenType: 'input_cached_token', nanos: 120000),
      ..._model('uncached'),
    ]);

    final models = await catalog.download();

    expect({for (final model in models) model.id: model.cachedInputPrice}, {'cached': 0.12, 'uncached': null});
    expect(models.first.inputPrice, 1);
  });

  test('marks the preview models', () async {
    body = _catalog([..._model('new', status: 'preview'), ..._model('stable')]);

    final models = await catalog.download();

    expect({for (final model in models) model.id: model.isPreview}, {'new': true, 'stable': false});
  });

  test('refuses an unreadable or empty catalog', () async {
    for (final content in ['not json', '[]', '{}', _catalog([])]) {
      body = content;

      await expectLater(catalog.download(), throwsFormatException, reason: content);
    }
  });

  test('refuses an error from the server', () async {
    status = HttpStatus.internalServerError;
    body = _catalog(_model('model'));

    await expectLater(catalog.download(), throwsA(isA<HttpException>()));
  });
}

// ---------------------------------------------------------------------------
// Catalog content
// ---------------------------------------------------------------------------

String _catalog(List<Map<String, dynamic>> products) => jsonEncode({'products': products});

List<Map<String, dynamic>> _model(
  String id, {
  String status = 'general_availability',
  String mode = 'realtime',
  String task = 'chat',
  int inputUnits = 0,
  int inputNanos = 1000000,
  int outputNanos = 1000000,
}) => [
  _product(
    id,
    tokenType: 'input_token',
    status: status,
    mode: mode,
    task: task,
    units: inputUnits,
    nanos: inputNanos,
  ),
  _product(id, tokenType: 'output_token', status: status, mode: mode, task: task, nanos: outputNanos),
];

Map<String, dynamic> _product(
  String id, {
  required String tokenType,
  String status = 'general_availability',
  String mode = 'realtime',
  String task = 'chat',
  int units = 0,
  int nanos = 1000000,
}) => {
  'product': id,
  'status': status,
  'price': {
    'retail_price': {'currency_code': 'EUR', 'units': units, 'nanos': nanos},
  },
  'unit_of_measure': {'unit': 'token', 'size': 1000},
  'properties': {
    'generative_apis': {
      'consumption_mode': mode,
      'token_type': tokenType,
      'tasks': [task],
    },
  },
};
