import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// AI provider, keys and models chosen on this device
// ---------------------------------------------------------------------------

class AiSettingsService {
  static const String providerKey = 'ai_provider';
  static const String apiKeyKey = 'ai_api_key';
  static const String modelKey = 'ai_model';
  static final RegExp _limitPattern = RegExp(r'^\d{1,4}$');

  final LocalStore _store;
  final AiModelService _models;
  final LogService _log;

  AiSettingsService(this._store, this._models, this._log);

  AiProvider get provider => AiProvider.values.asNameMap()[_store.meta(providerKey)] ?? AiProvider.scaleway;

  String? get apiKey => _store.meta(_keyOf(apiKeyKey, provider));

  String? get modelId => _store.meta(_keyOf(modelKey, provider));

  int limit(AiLimit limit) => int.tryParse(_store.meta(limit.key) ?? '') ?? limit.defaultValue;

  OpResult<void> setProvider(String name) {
    final chosen = AiProvider.values.asNameMap()[name.trim()];
    if (chosen == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.providerUnknown(name, AiProvider.names),
        detail: 'AI provider rejected: unknown name "$name"',
      );
    }
    return runWrite(_log, 'AI provider choice "${chosen.name}"', () => _store.setMeta(providerKey, chosen.name));
  }

  OpResult<void> setApiKey(String apiKey) {
    final provider = this.provider;
    final value = apiKey.trim();
    if (value.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.apiKeyRequired(provider.label),
        detail: 'AI API key of ${provider.label} rejected: it is empty',
      );
    }
    return runWrite(
      _log,
      'AI API key save of ${provider.label}',
      () => _store.setMeta(_keyOf(apiKeyKey, provider), value),
    );
  }

  OpResult<void> removeApiKey() => runWrite(
    _log,
    'AI API key removal of ${provider.label}',
    () => _store.removeMeta(_keyOf(apiKeyKey, provider)),
  );

  Future<OpResult<void>> setModel(String id) async {
    final provider = this.provider;
    final value = id.trim();
    final result = await _models.load(provider, apiKey);
    final list = result.data;
    if (list == null) return result;
    if (!list.models.contains(value)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: AiStrings.modelNotFound(value),
        detail: 'AI model "$value" rejected: not in the ${list.models.length} saved models of ${provider.label}',
      );
    }
    return runWrite(
      _log,
      'AI model choice "$value" of ${provider.label}',
      () => _store.setMeta(_keyOf(modelKey, provider), value),
    );
  }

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

  static String _keyOf(String key, AiProvider provider) =>
      provider == AiProvider.scaleway ? key : '${key}_${provider.name}';
}
