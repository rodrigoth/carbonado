import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// AI key and model chosen on this device
// ---------------------------------------------------------------------------

class AiSettingsService {
  static const String apiKeyKey = 'ai_api_key';
  static const String modelKey = 'ai_model';
  static final RegExp _limitPattern = RegExp(r'^\d{1,4}$');

  final LocalStore _store;
  final AiModelService _models;
  final LogService _log;

  AiSettingsService(this._store, this._models, this._log);

  String? get apiKey => _store.meta(apiKeyKey);

  String? get modelId => _store.meta(modelKey);

  int limit(AiLimit limit) => int.tryParse(_store.meta(limit.key) ?? '') ?? limit.defaultValue;

  OpResult<void> setApiKey(String apiKey) {
    final value = apiKey.trim();
    if (value.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: AiStrings.apiKeyRequired,
        detail: 'AI API key rejected: it is empty',
      );
    }
    return runWrite(_log, 'AI API key save', () => _store.setMeta(apiKeyKey, value));
  }

  OpResult<void> removeApiKey() => runWrite(_log, 'AI API key removal', () => _store.removeMeta(apiKeyKey));

  Future<OpResult<void>> setModel(String id) async {
    final value = id.trim();
    final result = await _models.load();
    final list = result.data;
    if (list == null) return result;
    if (!list.models.any((model) => model.id == value)) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: AiStrings.modelNotFound(value),
        detail: 'AI model "$value" rejected: not in the ${list.models.length} saved models',
      );
    }
    return runWrite(_log, 'AI model choice "$value"', () => _store.setMeta(modelKey, value));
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
}
