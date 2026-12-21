import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/dto/ai/ai_model.dart';

// ---------------------------------------------------------------------------
// Scaleway Product Catalog
// ---------------------------------------------------------------------------

class ScalewayCatalog {
  static const Duration _timeout = Duration(seconds: 30);
  static const String _realtime = 'realtime';
  static const String _chatTask = 'chat';
  static const String _inputToken = 'input_token';
  static const String _cachedInputToken = 'input_cached_token';
  static const String _outputToken = 'output_token';
  static const String _previewStatus = 'preview';
  static const Set<String> _removedStatuses = {'end_of_life', 'retired'};
  static const int _nanosPerUnit = 1000000000;
  static const int _tokensPerMillion = 1000000;
  static final Uri _defaultUrl = Uri.parse(
    'https://api.scaleway.com/product-catalog/v2alpha1/public-catalog/products'
    '?product_types=generative_apis&page_size=200',
  );

  final Uri url;

  ScalewayCatalog({Uri? url}) : url = url ?? _defaultUrl;

  Future<List<AiModel>> download() async {
    final http = HttpClient()..connectionTimeout = _timeout;
    try {
      return _parse(await _get(http).timeout(_timeout));
    } finally {
      http.close(force: true);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<String> _get(HttpClient http) async {
    final response = await (await http.getUrl(url)).close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('GET returned ${response.statusCode}', uri: url);
    }
    return utf8.decodeStream(response);
  }

  static List<AiModel> _parse(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) throw const FormatException('The catalog is not a JSON object');
    final products = json['products'];
    if (products is! List<dynamic>) throw const FormatException('The catalog has no products');

    final inputs = <String, double>{};
    final cachedInputs = <String, double>{};
    final outputs = <String, double>{};
    final previews = <String>{};
    for (final product in products) {
      if (product case {
        'product': final String id,
        'status': final String status,
        'price': {'retail_price': {'units': final int units, 'nanos': final int nanos}},
        'unit_of_measure': {'size': final int size},
        'properties': {
          'generative_apis': {
            'consumption_mode': _realtime,
            'token_type': final String tokenType,
            'tasks': final List<dynamic> tasks,
          },
        },
      } when tasks.contains(_chatTask) && !_removedStatuses.contains(status)) {
        final price = (units * _nanosPerUnit + nanos) * (_tokensPerMillion ~/ size) / _nanosPerUnit;
        if (tokenType == _inputToken) inputs[id] = price;
        if (tokenType == _cachedInputToken) cachedInputs[id] = price;
        if (tokenType == _outputToken) outputs[id] = price;
        if (status == _previewStatus) previews.add(id);
      }
    }

    final models = [
      for (final MapEntry(key: id, value: inputPrice) in inputs.entries)
        if (outputs[id] case final outputPrice?)
          AiModel(
            id: id,
            isPreview: previews.contains(id),
            inputPrice: inputPrice,
            cachedInputPrice: cachedInputs[id],
            outputPrice: outputPrice,
          ),
    ]..sort((a, b) => a.id.compareTo(b.id));
    if (models.isEmpty) throw const FormatException('The catalog has no chat model');
    return models;
  }
}
