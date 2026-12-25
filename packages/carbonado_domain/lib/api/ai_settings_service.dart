import 'dart:convert';

import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_preset.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// AI providers, keys and models saved on this device
// ---------------------------------------------------------------------------

class AiSettingsService {
  static const String providersKey = 'ai_providers';
  static const String providerKey = 'ai_provider';
  static const String apiKeyKey = 'ai_api_key';
  static const String modelKey = 'ai_model';
  static const List<AiPreset> _version140Providers = [AiPreset.scaleway, AiPreset.ovhcloud, AiPreset.mistral];
  static const int _portMax = 65535;
  static const Set<String> _schemes = {'http', 'https'};
  static final RegExp _trailingSlashes = RegExp(r'/+$');
  static final RegExp _limitPattern = RegExp(r'^\d{1,4}$');

  final LocalStore _store;
  final AiModelService _models;
  final LogService _log;

  AiSettingsService(this._store, this._models, this._log) {
    if (_store.meta(providersKey) == null) _store.database.transaction(_importVersion140);
  }

  List<AiProvider> get providers => [
    for (final json in jsonDecode(_store.meta(providersKey)!) as List<dynamic>)
      AiProvider.fromJson(json as Map<String, dynamic>),
  ];

  AiProvider? get provider {
    final id = _store.meta(providerKey);
    return providers.where((provider) => provider.id == id).firstOrNull;
  }

  String? get apiKey => _valueOf(apiKeyKey);

  String? get modelId => _valueOf(modelKey);

  int limit(AiLimit limit) => int.tryParse(_store.meta(limit.key) ?? '') ?? limit.defaultValue;

  // ---------------------------------------------------------------------------
  // Providers
  // ---------------------------------------------------------------------------

  OpResult<void> addProvider({required String name, required String url}) {
    final added = AiProvider(id: newId(), name: name.trim(), url: _cleanUrl(url));
    final checked = _check(added);
    if (!checked.ok) return checked;
    return runWrite(
      _log,
      'AI provider creation "${added.name}" (${added.url})',
      () => _store.database.transaction(() {
        _saveProviders([...providers, added]);
        _store.setMeta(providerKey, added.id);
      }),
    );
  }

  OpResult<void> updateProvider(String current, {String? name, String? url}) {
    final saved = _find(current);
    if (saved == null) return _unknownProvider(current);
    final updated = AiProvider(
      id: saved.id,
      name: name?.trim() ?? saved.name,
      url: url == null ? saved.url : _cleanUrl(url),
    );
    final checked = _check(updated);
    if (!checked.ok) return checked;
    return runWrite(
      _log,
      'AI provider update "${updated.name}" (${updated.url})',
      () => _store.database.transaction(() {
        _saveProviders([for (final provider in providers) provider.id == updated.id ? updated : provider]);
        if (updated.url != saved.url) _removeServerData(updated);
      }),
    );
  }

  OpResult<void> removeProvider(String name) {
    final removed = _find(name);
    if (removed == null) return _unknownProvider(name);
    return runWrite(
      _log,
      'AI provider removal "${removed.name}"',
      () => _store.database.transaction(() {
        final wasChosen = provider == removed;
        final left = [
          for (final provider in providers)
            if (provider != removed) provider,
        ];
        _saveProviders(left);
        _removeServerData(removed);
        if (!wasChosen) return;
        if (left.isEmpty) {
          _store.removeMeta(providerKey);
        } else {
          _store.setMeta(providerKey, left.first.id);
        }
      }),
    );
  }

  OpResult<void> setProvider(String name) {
    final chosen = _find(name);
    if (chosen == null) return _unknownProvider(name);
    return runWrite(_log, 'AI provider choice "${chosen.name}"', () => _store.setMeta(providerKey, chosen.id));
  }

  // ---------------------------------------------------------------------------
  // Key and model of the chosen provider
  // ---------------------------------------------------------------------------

  OpResult<void> setApiKey(String apiKey) {
    final provider = this.provider;
    if (provider == null) return _missingProvider();
    final value = apiKey.trim();
    if (value.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.apiKeyRequired(provider.name),
        detail: 'AI API key of ${provider.name} rejected: it is empty',
      );
    }
    return runWrite(
      _log,
      'AI API key save of ${provider.name}',
      () => _store.setMeta(_keyOf(apiKeyKey, provider), value),
    );
  }

  OpResult<void> removeApiKey() {
    final provider = this.provider;
    if (provider == null) return _missingProvider();
    return runWrite(
      _log,
      'AI API key removal of ${provider.name}',
      () => _store.removeMeta(_keyOf(apiKeyKey, provider)),
    );
  }

  OpResult<void> setModel(String id) {
    final provider = this.provider;
    if (provider == null) return _missingProvider();
    final value = id.trim();
    if (value.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.modelRequired,
        detail: 'AI model of ${provider.name} rejected: it is empty',
      );
    }
    final result = runWrite(
      _log,
      'AI model choice "$value" of ${provider.name}',
      () => _store.setMeta(_keyOf(modelKey, provider), value),
    );
    final list = _models.saved(provider);
    final isListed = list == null || list.models.contains(value);
    return isListed ? result : result.withWarning(AiStrings.modelNotInList(value));
  }

  // ---------------------------------------------------------------------------
  // Limits
  // ---------------------------------------------------------------------------

  OpResult<void> setLimit(String name, String number) {
    final checked = checkLimit(name, number);
    if (!checked.ok) return checked;
    final limit = AiLimit.values.byName(name.trim());
    final value = number.trim();
    return runWrite(_log, 'AI limit ${limit.name} $value', () => _store.setMeta(limit.key, value));
  }

  OpResult<void> checkLimit(String name, String number) {
    final limit = AiLimit.values.asNameMap()[name.trim()];
    if (limit == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.limitUnknown(name, AiLimit.names),
        detail: 'AI limit rejected: unknown name "$name"',
      );
    }
    final value = number.trim();
    final parsed = _limitPattern.hasMatch(value) ? int.parse(value) : null;
    if (parsed == null || parsed < limit.min || parsed > limit.max) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.limitRange(value, limit.min, limit.max),
        detail: 'AI limit ${limit.name} "$value" rejected, allowed: ${limit.min} to ${limit.max}',
      );
    }
    return const OpResult.ok();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static String _keyOf(String key, AiProvider provider) => '${key}_${provider.id}';

  static String _cleanUrl(String url) => url.trim().replaceFirst(_trailingSlashes, '');

  static bool _isPlainUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return _schemes.contains(uri.scheme) &&
          uri.host.isNotEmpty &&
          uri.port <= _portMax &&
          uri.userInfo.isEmpty &&
          !uri.hasQuery &&
          !uri.hasFragment;
    } on FormatException {
      return false;
    }
  }

  String? _valueOf(String key) {
    final provider = this.provider;
    return provider == null ? null : _store.meta(_keyOf(key, provider));
  }

  AiProvider? _find(String name) {
    final wanted = name.trim().toLowerCase();
    return providers.where((provider) => provider.name.toLowerCase() == wanted).firstOrNull;
  }

  void _saveProviders(List<AiProvider> providers) =>
      _store.setMeta(providersKey, jsonEncode([for (final provider in providers) provider.toJson()]));

  void _removeServerData(AiProvider provider) {
    _store
      ..removeMeta(_keyOf(apiKeyKey, provider))
      ..removeMeta(_keyOf(modelKey, provider));
    _models.remove(provider);
  }

  OpResult<void> _check(AiProvider provider) {
    if (provider.name.isEmpty || provider.name.length > AiProvider.nameMaxLength) {
      return _invalidProvider(
        AiStrings.providerNameInvalid(AiProvider.nameMaxLength),
        'the name has ${provider.name.length} characters',
      );
    }
    final sameName = _find(provider.name);
    if (sameName != null && sameName.id != provider.id) {
      return _invalidProvider(AiStrings.providerNameUsed(provider.name), 'the name "${provider.name}" is already used');
    }
    if (!_isPlainUrl(provider.url)) {
      return _invalidProvider(AiStrings.providerUrlInvalid, 'the URL is not a plain http or https address');
    }
    return const OpResult.ok();
  }

  OpResult<void> _invalidProvider(String message, String reason) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: 'AI provider rejected: $reason');

  OpResult<void> _unknownProvider(String name) => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AiStrings.providerUnknown(name),
    detail: 'AI provider rejected: unknown name "$name"',
  );

  OpResult<void> _missingProvider() => failWithLog(
    _log,
    code: OpErrorCode.notFound,
    message: AiStrings.providerMissing,
    detail: 'AI setting rejected: no provider is chosen',
  );

  // ---------------------------------------------------------------------------
  // Settings saved by version 1.4.0 and earlier
  // ---------------------------------------------------------------------------

  void _importVersion140() {
    for (final key in const [apiKeyKey, modelKey]) {
      final value = _store.meta(key);
      if (value == null) continue;
      _store
        ..setMeta('${key}_${AiPreset.scaleway.name}', value)
        ..removeMeta(key);
    }
    final chosenId = _store.meta(providerKey);
    final imported = [
      for (final preset in _version140Providers)
        if (preset.name == chosenId ||
            _store.meta('${apiKeyKey}_${preset.name}') != null ||
            _store.meta('${modelKey}_${preset.name}') != null)
          AiProvider(id: preset.name, name: preset.label, url: preset.url),
    ];
    _saveProviders(imported);
    if (chosenId == null && imported.isNotEmpty) _store.setMeta(providerKey, imported.first.id);
  }
}
