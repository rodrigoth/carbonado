import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_catalog.dart';
import 'package:carbonado_domain/ai/ai_http.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// AI model service test suite
// ---------------------------------------------------------------------------

final class _RecordingLog implements LogService {
  final List<String> lines = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    lines.add(invocation.positionalArguments.join(' '));
  }
}

class _FakeCatalog extends AiCatalog {
  Exception? error;
  int downloads = 0;
  Future<void>? wait;

  @override
  Future<List<String>> download(AiProvider provider, String? apiKey) async {
    downloads++;
    await wait;
    if (error case final error?) throw error;
    return ['${provider.id}-model'];
  }
}

void main() {
  const provider = AiProvider(id: 'scaleway', name: 'Scaleway', url: 'http://127.0.0.1:1');
  const other = AiProvider(id: 'other', name: 'Other', url: 'http://127.0.0.1:2');
  const apiKey = 'secret';
  const downloaded = 'scaleway-model';
  const list = AiModelList(downloadedMs: 1700000000000, models: ['large', 'small']);
  late LocalStore store;
  late _FakeCatalog catalog;
  late AiModelService service;

  setUp(() {
    store = LocalStore.inMemory();
    catalog = _FakeCatalog();
    service = AiModelService(store, const NullLogService(), catalog: catalog);
  });

  tearDown(() => store.close());

  test('has no list before the first save', () {
    expect(service.saved(provider), isNull);
  });

  test('saves nothing when the session closes during a download', () async {
    final download = Completer<void>();
    catalog.wait = download.future;
    final refresh = service.refresh(provider, apiKey);

    service.close();
    store.close();
    download.complete();

    expect((await refresh).code, OpErrorCode.cancelled);
  });

  test('reads back the saved list', () {
    expect(service.save(provider, list).ok, isTrue);

    final saved = service.saved(provider)!;
    expect(saved.downloadedMs, list.downloadedMs);
    expect(saved.models, list.models);
  });

  test('replaces the previous list', () {
    service
      ..save(provider, list)
      ..save(provider, const AiModelList(downloadedMs: 1800000000000, models: []));

    expect(service.saved(provider)!.downloadedMs, 1800000000000);
    expect(service.saved(provider)!.models, isEmpty);
  });

  test('does not add the list to the sync blocks', () {
    final before = store.blocks.waiting(store.deviceId).length;

    service.save(provider, list);

    expect(store.blocks.waiting(store.deviceId).length, before);
  });

  test('load downloads the list once, then reads the saved one', () async {
    expect((await service.load(provider, apiKey)).data!.models.single, downloaded);
    expect((await service.load(provider, apiKey)).data!.models.single, downloaded);

    expect(catalog.downloads, 1);
  });

  test('load ignores the list saved by version 1.3.0 and downloads a new one', () async {
    store.setMeta(
      'ai_models',
      '{"downloadedMs":1700000000000,"models":[{"id":"old","preview":false,"inputPrice":1.0,'
          '"cachedInputPrice":null,"outputPrice":2.0}]}',
    );

    expect(service.saved(provider), isNull);
    expect((await service.load(provider, apiKey)).data!.models.single, downloaded);
  });

  test('refresh replaces the saved list and its date', () async {
    service.save(provider, list);

    final result = await service.refresh(provider, apiKey);

    expect(result.data!.models.single, downloaded);
    expect(service.saved(provider)!.models.single, downloaded);
    expect(service.saved(provider)!.downloadedMs, greaterThan(list.downloadedMs));
  });

  test('a failed download keeps the saved list and returns a message', () async {
    service.save(provider, list);

    for (final error in [
      const SocketException('offline'),
      TimeoutException('slow'),
      const FormatException('unreadable'),
    ]) {
      catalog.error = error;
      final result = await service.refresh(provider, apiKey);

      expect(result.code, OpErrorCode.serviceFailure, reason: '$error');
      expect(result.message, AiStrings.modelsDownloadFailed);
      expect(service.saved(provider)!.encode(), list.encode());
    }
  });

  test('keeps one list per provider', () async {
    await service.load(provider, apiKey);
    await service.load(other, apiKey);

    expect(service.saved(provider)!.models, ['scaleway-model']);
    expect(service.saved(other)!.models, ['other-model']);

    service.remove(provider);
    expect(service.saved(provider), isNull);
    expect(service.saved(other)!.models, ['other-model']);
  });

  test('ignores a list downloaded from the previous URL of the provider', () async {
    await service.refresh(provider, apiKey);

    expect(service.saved(AiProvider(id: provider.id, name: provider.name, url: other.url)), isNull);
    expect(service.saved(provider)!.models.single, downloaded);
  });

  test('a refused download asks for a key or reports the refused one', () async {
    catalog.error = const AiKeyRefusedException(statusCode: 401, reason: 'no access');

    expect((await service.refresh(provider, null)).message, AiStrings.apiKeyMissing('Scaleway'));
    expect((await service.refresh(provider, apiKey)).message, AiStrings.apiKeyRefused('Scaleway'));
  });

  test('never logs the key', () async {
    final log = _RecordingLog();
    final service = AiModelService(store, log, catalog: const AiCatalog());

    final result = await service.refresh(provider, '$apiKey\nbroken');

    expect(result.message, AiStrings.modelsDownloadFailed);
    expect(log.lines.join(), contains('Scaleway'));
    expect(log.lines.join(), isNot(contains(apiKey)));
  });

  test('load without a saved list or network returns a message', () async {
    catalog.error = const SocketException('offline');

    expect((await service.load(provider, apiKey)).message, AiStrings.modelsDownloadFailed);
    expect(service.saved(provider), isNull);
  });
}
