import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_catalog.dart';
import 'package:carbonado_domain/ai/ai_http.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// AI models of each provider saved on this device
// ---------------------------------------------------------------------------

class AiModelService {
  static const String _modelsKey = 'ai_model_list';

  final LocalStore _store;
  final LogService _log;
  final AiCatalog _catalog;
  bool _closed = false;

  AiModelService(this._store, this._log, {AiCatalog? catalog}) : _catalog = catalog ?? const AiCatalog();

  void close() => _closed = true;

  Future<OpResult<AiModelList>> load(AiProvider provider, String? apiKey) async {
    final list = saved(provider);
    return list == null ? refresh(provider, apiKey) : OpResult.okData(list);
  }

  Future<OpResult<AiModelList>> refresh(AiProvider provider, String? apiKey) async {
    try {
      final models = await _catalog.download(provider, apiKey);
      if (_closed) {
        return failWithLog(
          _log,
          code: OpErrorCode.cancelled,
          message: AiStrings.modelsDownloadFailed,
          detail: 'AI model list not saved: the session is closed',
        );
      }
      return save(provider, AiModelList(downloadedMs: DateTime.now().millisecondsSinceEpoch, models: models, url: provider.url));
    } on AiKeyRefusedException catch (error) {
      return _failed(
        provider,
        apiKey == null ? AiStrings.apiKeyMissing(provider.name) : AiStrings.apiKeyRefused(provider.name),
        '$error',
      );
    } on IOException catch (error) {
      return _failed(provider, AiStrings.modelsDownloadFailed, '$error');
    } on TimeoutException catch (error) {
      return _failed(provider, AiStrings.modelsDownloadFailed, '$error');
    } on FormatException {
      return _failed(provider, AiStrings.modelsDownloadFailed, 'the request or the reply has an invalid format');
    }
  }

  AiModelList? saved(AiProvider provider) {
    final text = _store.meta(_keyOf(provider));
    if (text == null) return null;
    final list = AiModelList.decode(text);
    return list.url == null || list.url == provider.url ? list : null;
  }

  OpResult<AiModelList> save(AiProvider provider, AiModelList list) =>
      runWrite(_log, 'AI model list save of ${provider.name} (${list.models.length} models)', () {
        _store.setMeta(_keyOf(provider), list.encode());
        return list;
      });

  void remove(AiProvider provider) => _store.removeMeta(_keyOf(provider));

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static String _keyOf(AiProvider provider) => '${_modelsKey}_${provider.id}';

  OpResult<AiModelList> _failed(AiProvider provider, String message, String reason) => failWithLog(
    _log,
    code: OpErrorCode.serviceFailure,
    message: message,
    detail: 'AI model list download of ${provider.name} failed: $reason',
  );
}
