import 'dart:convert';

// ---------------------------------------------------------------------------
// Saved AI models of one provider, with the time of their download
// ---------------------------------------------------------------------------

class AiModelList {
  static const String _downloadedField = 'downloadedMs';
  static const String _modelsField = 'models';

  final int downloadedMs;
  final List<String> models;

  const AiModelList({required this.downloadedMs, required this.models});

  String encode() => jsonEncode({_downloadedField: downloadedMs, _modelsField: models});

  factory AiModelList.decode(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return AiModelList(
      downloadedMs: json[_downloadedField] as int,
      models: (json[_modelsField] as List<dynamic>).cast<String>(),
    );
  }
}
