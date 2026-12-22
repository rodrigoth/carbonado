import 'package:test/test.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// AI settings service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late AiSettingsService settings;

  setUp(() {
    store = LocalStore.inMemory();
    final models = AiModelService(store, log)
      ..save(AiProvider.scaleway, const AiModelList(downloadedMs: 0, models: ['small']))
      ..save(AiProvider.mistral, const AiModelList(downloadedMs: 0, models: ['foreign']));
    settings = AiSettingsService(store, models, log);
  });

  tearDown(() => store.close());

  test('has no key and no model at first', () {
    expect(settings.apiKey, isNull);
    expect(settings.modelId, isNull);
  });

  test('saves the trimmed key and removes it', () {
    expect(settings.setApiKey(' secret ').ok, isTrue);
    expect(settings.apiKey, 'secret');

    expect(settings.removeApiKey().ok, isTrue);
    expect(settings.apiKey, isNull);
  });

  test('refuses an empty key and keeps the saved one', () {
    settings.setApiKey('secret');

    final result = settings.setApiKey(' ');

    expect(result.code, OpErrorCode.invalidValue);
    expect(result.message, AiStrings.apiKeyRequired('Scaleway'));
    expect(settings.apiKey, 'secret');
  });

  test('saves a model of the list', () async {
    expect((await settings.setModel('small')).ok, isTrue);
    expect(settings.modelId, 'small');
  });

  test('refuses a model that is not in the list', () async {
    await settings.setModel('small');

    final result = await settings.setModel('other');

    expect(result.code, OpErrorCode.notFound);
    expect(result.message, AiStrings.modelNotFound('other'));
    expect(settings.modelId, 'small');
  });

  test('refuses a model of another provider', () async {
    expect((await settings.setModel('foreign')).code, OpErrorCode.notFound);
    expect(settings.modelId, isNull);
  });

  test('uses the key and the model saved by version 1.3.0 for Scaleway', () {
    store
      ..setMeta('ai_api_key', 'old-key')
      ..setMeta('ai_model', 'old-model');

    expect(settings.provider, AiProvider.scaleway);
    expect(settings.apiKey, 'old-key');
    expect(settings.modelId, 'old-model');
  });

  test('keeps one key and one model per provider', () async {
    settings.setApiKey('scaleway-key');
    await settings.setModel('small');

    expect(settings.setProvider(' mistral ').ok, isTrue);
    expect(settings.provider, AiProvider.mistral);
    expect(settings.apiKey, isNull);
    expect(settings.modelId, isNull);
    settings.setApiKey('mistral-key');
    expect((await settings.setModel('foreign')).ok, isTrue);

    settings.setProvider('scaleway');
    expect(settings.apiKey, 'scaleway-key');
    expect(settings.modelId, 'small');

    settings
      ..removeApiKey()
      ..setProvider('mistral');
    expect(settings.apiKey, 'mistral-key');
    expect(settings.modelId, 'foreign');
  });

  test('refuses an unknown provider and keeps the saved one', () {
    settings.setProvider('ovhcloud');

    final result = settings.setProvider('other');

    expect(result.code, OpErrorCode.invalidValue);
    expect(result.message, AiStrings.providerUnknown('other', AiProvider.names));
    expect(settings.provider, AiProvider.ovhcloud);
  });

  test('saves each limit in its range', () {
    for (final limit in AiLimit.values) {
      expect(settings.limit(limit), limit.defaultValue);
      for (final value in [limit.min, limit.max]) {
        expect(settings.setLimit(limit.name, ' $value ').ok, isTrue);
        expect(settings.limit(limit), value);
      }
    }
  });

  test('refuses a limit out of its range and keeps the saved one', () {
    for (final limit in AiLimit.values) {
      settings.setLimit(limit.name, '15');

      for (final value in ['${limit.min - 1}', '${limit.max + 1}', '-20', 'many', '']) {
        expect(settings.setLimit(limit.name, value).message, AiStrings.limitRange(value, limit.min, limit.max));
      }
      expect(settings.limit(limit), 15);
    }
  });

  test('checks a limit without saving it', () {
    expect(settings.checkLimit('rounds', '15').ok, isTrue);
    expect(settings.checkLimit('rounds', '99').code, OpErrorCode.invalidValue);
    expect(settings.limit(AiLimit.rounds), AiLimit.rounds.defaultValue);
  });

  test('refuses an unknown limit', () {
    final result = settings.setLimit('other', '15');

    expect(result.code, OpErrorCode.invalidValue);
    expect(result.message, AiStrings.limitUnknown('other', AiLimit.names));
  });
}
