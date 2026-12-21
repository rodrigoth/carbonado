// ---------------------------------------------------------------------------
// AI chat model, with prices in euros per million tokens
// ---------------------------------------------------------------------------

class AiModel {
  static const String _idField = 'id';
  static const String _previewField = 'preview';
  static const String _inputPriceField = 'inputPrice';
  static const String _cachedInputPriceField = 'cachedInputPrice';
  static const String _outputPriceField = 'outputPrice';

  final String id;
  final bool isPreview;
  final double inputPrice;
  final double? cachedInputPrice;
  final double outputPrice;

  const AiModel({
    required this.id,
    required this.isPreview,
    required this.inputPrice,
    required this.outputPrice,
    this.cachedInputPrice,
  });

  Map<String, dynamic> toJson() => {
    _idField: id,
    _previewField: isPreview,
    _inputPriceField: inputPrice,
    _cachedInputPriceField: cachedInputPrice,
    _outputPriceField: outputPrice,
  };

  factory AiModel.fromJson(Map<String, dynamic> json) => AiModel(
    id: json[_idField] as String,
    isPreview: json[_previewField] as bool,
    inputPrice: json[_inputPriceField] as double,
    cachedInputPrice: json[_cachedInputPriceField] as double?,
    outputPrice: json[_outputPriceField] as double,
  );
}
