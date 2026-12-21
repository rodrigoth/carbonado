import 'dart:convert';

import 'package:carbonado_domain/dto/ai/ai_model.dart';

// ---------------------------------------------------------------------------
// Saved AI models, with the time of their download
// ---------------------------------------------------------------------------

class AiModelList {
  static const String _downloadedField = 'downloadedMs';
  static const String _modelsField = 'models';

  final int downloadedMs;
  final List<AiModel> models;

  const AiModelList({required this.downloadedMs, required this.models});

  String encode() => jsonEncode({
    _downloadedField: downloadedMs,
    _modelsField: [for (final model in models) model.toJson()],
  });

  factory AiModelList.decode(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return AiModelList(
      downloadedMs: json[_downloadedField] as int,
      models: [
        for (final model in json[_modelsField] as List<dynamic>) AiModel.fromJson(model as Map<String, dynamic>),
      ],
    );
  }
}
