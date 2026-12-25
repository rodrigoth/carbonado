import 'package:test/test.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_preset.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// AI settings service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  const list = AiModelList(downloadedMs: 0, models: ['small']);
  late LocalStore store;
  late AiModelService models;
  late AiSettingsService settings;

  setUp(() {
    store = LocalStore.inMemory();
    models = AiModelService(store, log);
    settings = AiSettingsService(store, models, log);
  });

  tearDown(() => store.close());

  void addServer({String name = 'Server', String url = 'https://api.example.com/v1'}) =>
      expect(settings.addProvider(name: name, url: url).ok, isTrue);

  List<String> names() => [for (final provider in settings.providers) provider.name];

  // ---------------------------------------------------------------------------
  // Providers
  // ---------------------------------------------------------------------------

  test('has no provider at first and refuses a key and a model', () {
    expect(settings.providers, isEmpty);
    expect(settings.provider, isNull);
    expect(settings.apiKey, isNull);
    expect(settings.modelId, isNull);
    for (final result in [settings.setApiKey('secret'), settings.removeApiKey(), settings.setModel('small')]) {
      expect(result.code, OpErrorCode.notFound);
      expect(result.message, AiStrings.providerMissing);
    }
  });

  test('adds a cleaned provider and chooses it', () {
    addServer(name: ' Server ', url: ' https://api.example.com/v1/ ');

    expect(settings.provider!.name, 'Server');
    expect(settings.provider!.url, 'https://api.example.com/v1');
    expect(settings.provider!.chatUrl.toString(), 'https://api.example.com/v1/chat/completions');
  });

  test('accepts the URL of every preset', () {
    for (final preset in AiPreset.values) {
      addServer(name: preset.label, url: preset.url);
    }
    expect(names(), [for (final preset in AiPreset.values) preset.label]);
  });

  test('refuses an invalid name, a used name and an invalid URL', () {
    addServer();

    for (final name in [' ', 'x' * (AiProvider.nameMaxLength + 1)]) {
      final result = settings.addProvider(name: name, url: 'https://other.example.com');
      expect(result.message, AiStrings.providerNameInvalid(AiProvider.nameMaxLength));
    }
    expect(
      settings.addProvider(name: 'server', url: 'https://other.example.com').message,
      AiStrings.providerNameUsed('server'),
    );
    for (final url in [
      '',
      'api.example.com/v1',
      'ftp://api.example.com',
      'https://',
      'https://user:password@api.example.com',
      'https://api.example.com/v1?key=secret',
      'https://api.example.com/v1#part',
      'http://localhost:99999',
      'http://localhost:99999999999999999999',
      'http://[broken',
    ]) {
      expect(settings.addProvider(name: 'Other', url: url).message, AiStrings.providerUrlInvalid, reason: url);
    }
    expect(names(), ['Server']);
  });

  test('keeps one key and one model per provider', () {
    addServer(name: 'First');
    settings
      ..setApiKey('first-key')
      ..setModel('small');
    addServer(name: 'Second');
    expect(settings.apiKey, isNull);
    expect(settings.modelId, isNull);
    settings.setApiKey('second-key');

    expect(settings.setProvider(' first ').ok, isTrue);
    expect(settings.apiKey, 'first-key');
    expect(settings.modelId, 'small');

    settings
      ..removeApiKey()
      ..setProvider('Second');
    expect(settings.apiKey, 'second-key');
  });

  test('refuses an unknown provider and keeps the chosen one', () {
    addServer();

    for (final result in [
      settings.setProvider('other'),
      settings.updateProvider('other', name: 'New'),
      settings.removeProvider('other'),
    ]) {
      expect(result.code, OpErrorCode.notFound);
      expect(result.message, AiStrings.providerUnknown('other'));
    }
    expect(settings.provider!.name, 'Server');
  });

  test('a new name keeps the key, the model and the list', () {
    addServer();
    settings
      ..setApiKey('secret')
      ..setModel('small');
    models.save(settings.provider!, list);

    expect(settings.updateProvider('Server', name: 'SERVER', url: 'https://api.example.com/v1/').ok, isTrue);

    expect(settings.provider!.name, 'SERVER');
    expect(settings.apiKey, 'secret');
    expect(settings.modelId, 'small');
    expect(models.saved(settings.provider!), isNotNull);
  });

  test('a new URL removes the key, the model and the list', () {
    addServer();
    settings
      ..setApiKey('secret')
      ..setModel('small');
    models.save(settings.provider!, list);

    expect(settings.updateProvider('Server', url: 'https://other.example.com').ok, isTrue);

    expect(settings.provider!.url, 'https://other.example.com');
    expect(settings.apiKey, isNull);
    expect(settings.modelId, isNull);
    expect(models.saved(settings.provider!), isNull);
  });

  test('an edit cannot take the name of another provider', () {
    addServer(name: 'First');
    addServer(name: 'Second');

    expect(settings.updateProvider('Second', name: 'first').message, AiStrings.providerNameUsed('first'));
    expect(names(), ['First', 'Second']);
  });

  test('removing the chosen provider deletes its key and chooses another one', () {
    addServer(name: 'First');
    addServer(name: 'Second');
    settings.setApiKey('secret');
    final removed = settings.provider!;

    expect(settings.removeProvider('Second').ok, isTrue);
    expect(settings.provider!.name, 'First');
    expect(store.meta('${AiSettingsService.apiKeyKey}_${removed.id}'), isNull);

    settings.removeProvider('First');
    expect(settings.provider, isNull);
  });

  test('removing another provider keeps the chosen one', () {
    addServer(name: 'First');
    addServer(name: 'Second');

    settings.removeProvider('First');

    expect(settings.provider!.name, 'Second');
  });

  test('the privacy message warns about http outside this computer', () {
    bool isExposed(String url) => AiProvider(id: 'id', name: 'Server', url: url).isExposed;

    for (final url in ['https://api.example.com', 'http://localhost:11434/v1', 'http://127.0.0.1:1', 'http://[::1]:1']) {
      expect(isExposed(url), isFalse, reason: url);
    }
    for (final url in ['http://192.168.1.20:11434/v1', 'HTTP://api.example.com']) {
      expect(isExposed(url), isTrue, reason: url);
    }
    const exposed = AiProvider(id: 'id', name: 'Server', url: 'http://192.168.1.20');
    expect(AiStrings.privacy(exposed), endsWith(DomainStrings.current.aiPrivacyExposed));
  });

  // ---------------------------------------------------------------------------
  // Settings saved by version 1.4.0 and earlier
  // ---------------------------------------------------------------------------

  test('imports the key and the model saved by version 1.3.0 for Scaleway', () {
    _forgetProviders(store);
    store
      ..setMeta('ai_api_key', 'old-key')
      ..setMeta('ai_model', 'old-model');

    final imported = AiSettingsService(store, models, log);

    expect(imported.providers.single.name, 'Scaleway');
    expect(imported.provider!.url, AiPreset.scaleway.url);
    expect(imported.apiKey, 'old-key');
    expect(imported.modelId, 'old-model');
    expect(store.meta('ai_api_key'), isNull);
  });

  test('imports the providers and the choice saved by version 1.4.0', () {
    _forgetProviders(store);
    store
      ..setMeta('ai_api_key', 'scaleway-key')
      ..setMeta('ai_provider', 'mistral')
      ..setMeta('ai_api_key_mistral', 'mistral-key')
      ..setMeta('ai_model_mistral', 'medium')
      ..setMeta('ai_model_list_mistral', list.encode());

    AiSettingsService(store, models, log);
    final imported = AiSettingsService(store, models, log);

    expect([for (final provider in imported.providers) provider.name], ['Scaleway', 'Mistral']);
    expect(imported.provider!.name, 'Mistral');
    expect(imported.apiKey, 'mistral-key');
    expect(imported.modelId, 'medium');
    expect(models.saved(imported.provider!)!.models, list.models);
    imported.setProvider('Scaleway');
    expect(imported.apiKey, 'scaleway-key');
  });

  test('imports a chosen provider without a key or a model', () {
    _forgetProviders(store);
    store.setMeta('ai_provider', 'ovhcloud');

    expect(AiSettingsService(store, models, log).provider!.name, 'OVHcloud');
  });

  // ---------------------------------------------------------------------------
  // Key and model
  // ---------------------------------------------------------------------------

  test('saves the trimmed key and removes it', () {
    addServer();
    expect(settings.setApiKey(' secret ').ok, isTrue);
    expect(settings.apiKey, 'secret');

    expect(settings.removeApiKey().ok, isTrue);
    expect(settings.apiKey, isNull);
  });

  test('refuses an empty key and keeps the saved one', () {
    addServer();
    settings.setApiKey('secret');

    final result = settings.setApiKey(' ');

    expect(result.code, OpErrorCode.invalidValue);
    expect(result.message, AiStrings.apiKeyRequired('Server'));
    expect(settings.apiKey, 'secret');
  });

  test('saves a typed model, with a warning when it is not in the list', () {
    addServer();
    expect(settings.setModel(' typed ').warning, isNull);
    expect(settings.modelId, 'typed');

    models.save(settings.provider!, list);
    expect(settings.setModel('small').warning, isNull);
    final result = settings.setModel('other');
    expect(result.ok, isTrue);
    expect(result.warning, AiStrings.modelNotInList('other'));
    expect(settings.modelId, 'other');

    expect(settings.setModel(' ').message, AiStrings.modelRequired);
    expect(settings.modelId, 'other');
  });

  // ---------------------------------------------------------------------------
  // Limits
  // ---------------------------------------------------------------------------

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

void _forgetProviders(LocalStore store) => store.removeMeta(AiSettingsService.providersKey);
