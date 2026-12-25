import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_http.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';

// ---------------------------------------------------------------------------
// Models listed by the API of a provider
// ---------------------------------------------------------------------------

class AiCatalog {
  static const Duration _timeout = Duration(seconds: 30);

  const AiCatalog();

  Future<List<String>> download(AiProvider provider, String? apiKey) async {
    final url = provider.modelsUrl;
    final http = AiHttp.open(_timeout);
    try {
      return _parse(await _get(http, url, apiKey).timeout(_timeout));
    } on HandshakeException catch (error) {
      throw HttpException('$error', uri: url);
    } finally {
      http.close(force: true);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<String> _get(HttpClient http, Uri url, String? apiKey) async {
    final request = await http.getUrl(url);
    if (apiKey != null) AiHttp.addKey(request, apiKey);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) throw await AiHttp.failure(response, url, secrets: [?apiKey]);
    return utf8.decodeStream(response);
  }

  static List<String> _parse(String body) {
    if (jsonDecode(body) case {'data': final List<dynamic> entries} || final List<dynamic> entries) {
      final ids = {
        for (final entry in entries)
          if (entry case {'id': final String id} when _canChat(entry)) id,
      };
      if (ids.isNotEmpty) return ids.toList()..sort();
    }
    throw const FormatException('The list has no chat model');
  }

  static bool _canChat(Map<dynamic, dynamic> entry) => switch (entry) {
    {'max_completion_tokens': 0} => false,
    {'capabilities': {'function_calling': false}} => false,
    {'supported_parameters': final List<dynamic> parameters} => parameters.contains('tools'),
    _ => true,
  };
}
