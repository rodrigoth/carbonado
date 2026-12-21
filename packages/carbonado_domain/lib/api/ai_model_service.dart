import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/ai/scaleway_catalog.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// AI models and prices saved on this device
// ---------------------------------------------------------------------------

class AiModelService {
  static const String modelsKey = 'ai_models';

  final LocalStore _store;
  final LogService _log;
  final ScalewayCatalog _catalog;
  bool _closed = false;

  AiModelService(this._store, this._log, {ScalewayCatalog? catalog}) : _catalog = catalog ?? ScalewayCatalog();

  void close() => _closed = true;

  Future<OpResult<AiModelList>> load() async {
    final list = saved();
    return list == null ? refresh() : OpResult.okData(list);
  }

  Future<OpResult<AiModelList>> refresh() async {
    try {
      final models = await _catalog.download();
      if (_closed) {
        return failWithLog(
          _log,
          code: OpErrorCode.cancelled,
          message: AiStrings.modelsDownloadFailed,
          detail: 'AI model list not saved: the session is closed',
        );
      }
      return save(AiModelList(downloadedMs: DateTime.now().millisecondsSinceEpoch, models: models));
    } on IOException catch (error) {
      return _downloadFailed(error);
    } on TimeoutException catch (error) {
      return _downloadFailed(error);
    } on FormatException catch (error) {
      return _downloadFailed(error);
    }
  }

  AiModelList? saved() {
    final text = _store.meta(modelsKey);
    return text == null ? null : AiModelList.decode(text);
  }

  OpResult<AiModelList> save(AiModelList list) =>
      runWrite(_log, 'AI model list save (${list.models.length} models)', () {
        _store.setMeta(modelsKey, list.encode());
        return list;
      });

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  OpResult<AiModelList> _downloadFailed(Exception error) => failWithLog(
    _log,
    code: OpErrorCode.serviceFailure,
    message: AiStrings.modelsDownloadFailed,
    detail: 'AI model list download from ${_catalog.url} failed: $error',
  );
}
