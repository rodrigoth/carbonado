import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/ai/scaleway_catalog.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_model.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// AI model service test suite
// ---------------------------------------------------------------------------

class _FakeCatalog extends ScalewayCatalog {
  List<AiModel> models = const [AiModel(id: 'downloaded', isPreview: false, inputPrice: 1, outputPrice: 2)];
  Exception? error;
  int downloads = 0;
  Future<void>? wait;

  @override
  Future<List<AiModel>> download() async {
    downloads++;
    await wait;
    if (error case final error?) throw error;
    return models;
  }
}

void main() {
  const list = AiModelList(
    downloadedMs: 1700000000000,
    models: [
      AiModel(id: 'large', isPreview: true, inputPrice: 2, cachedInputPrice: 0.4, outputPrice: 7.5),
      AiModel(id: 'small', isPreview: false, inputPrice: 0.15, outputPrice: 0.075),
    ],
  );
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
    expect(service.saved(), isNull);
  });

  test('saves nothing when the session closes during a download', () async {
    final download = Completer<void>();
    catalog.wait = download.future;
    final refresh = service.refresh();

    service.close();
    store.close();
    download.complete();

    expect((await refresh).code, OpErrorCode.cancelled);
  });

  test('reads back the saved list', () {
    expect(service.save(list).ok, isTrue);

    final saved = service.saved()!;
    expect(saved.downloadedMs, list.downloadedMs);
    expect(saved.models.map((model) => model.toJson()), list.models.map((model) => model.toJson()));
  });

  test('replaces the previous list', () {
    service
      ..save(list)
      ..save(const AiModelList(downloadedMs: 1800000000000, models: []));

    expect(service.saved()!.downloadedMs, 1800000000000);
    expect(service.saved()!.models, isEmpty);
  });

  test('does not add the list to the sync blocks', () {
    final before = store.blocks.waiting(store.deviceId).length;

    service.save(list);

    expect(store.blocks.waiting(store.deviceId).length, before);
  });

  test('load downloads the list once, then reads the saved one', () async {
    expect((await service.load()).data!.models.single.id, 'downloaded');
    expect((await service.load()).data!.models.single.id, 'downloaded');

    expect(catalog.downloads, 1);
  });

  test('refresh replaces the saved list and its date', () async {
    service.save(list);

    final result = await service.refresh();

    expect(result.data!.models.single.id, 'downloaded');
    expect(service.saved()!.models.single.id, 'downloaded');
    expect(service.saved()!.downloadedMs, greaterThan(list.downloadedMs));
  });

  test('a failed download keeps the saved list and returns a message', () async {
    service.save(list);

    for (final error in [
      const SocketException('offline'),
      TimeoutException('slow'),
      const FormatException('unreadable'),
    ]) {
      catalog.error = error;
      final result = await service.refresh();

      expect(result.code, OpErrorCode.serviceFailure, reason: '$error');
      expect(result.message, AiStrings.modelsDownloadFailed);
      expect(service.saved()!.encode(), list.encode());
    }
  });

  test('load without a saved list or network returns a message', () async {
    catalog.error = const SocketException('offline');

    expect((await service.load()).message, AiStrings.modelsDownloadFailed);
    expect(service.saved(), isNull);
  });
}
