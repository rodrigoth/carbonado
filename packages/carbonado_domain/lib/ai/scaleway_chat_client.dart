import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_lookups.dart';
import 'package:carbonado_domain/dto/ai/ai_message.dart';
import 'package:carbonado_domain/dto/ai/ai_reply.dart';
import 'package:carbonado_domain/dto/ai/ai_tool_call.dart';
import 'package:carbonado_domain/dto/ai/ai_usage.dart';

// ---------------------------------------------------------------------------
// API key refused by Scaleway
// ---------------------------------------------------------------------------

class AiKeyRefusedException implements Exception {
  final int statusCode;

  const AiKeyRefusedException(this.statusCode);
}

// ---------------------------------------------------------------------------
// Scaleway chat completions
// ---------------------------------------------------------------------------

class ScalewayChatClient {
  static const Duration _connectionTimeout = Duration(seconds: 30);
  static const String _bearer = 'Bearer';
  static const Set<int> _refusedStatuses = {HttpStatus.unauthorized, HttpStatus.forbidden};
  static final Uri _defaultUrl = Uri.parse('https://api.scaleway.ai/v1/chat/completions');

  final Uri url;
  HttpClient? _http;

  ScalewayChatClient({Uri? url}) : url = url ?? _defaultUrl;

  Future<AiReply> send({
    required String apiKey,
    required String model,
    required List<AiMessage> messages,
    required List<AiLookup> lookups,
    required Duration timeout,
  }) async {
    final body = jsonEncode({
      'model': model,
      'messages': [for (final message in messages) message.toJson()],
      'tools': [for (final lookup in lookups) lookup.toJson()],
    });
    final http = _http = HttpClient()..connectionTimeout = _connectionTimeout;
    try {
      return _parse(await _post(http, apiKey, body).timeout(timeout));
    } finally {
      http.close(force: true);
    }
  }

  void abort() => _http?.close(force: true);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<String> _post(HttpClient http, String apiKey, String body) async {
    final request = await http.postUrl(url);
    request.headers
      ..contentType = ContentType.json
      ..set(HttpHeaders.authorizationHeader, '$_bearer $apiKey');
    request.add(utf8.encode(body));
    final response = await request.close();
    if (_refusedStatuses.contains(response.statusCode)) throw AiKeyRefusedException(response.statusCode);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('POST returned ${response.statusCode}', uri: url);
    }
    return utf8.decodeStream(response);
  }

  AiReply _parse(String text) {
    final json = jsonDecode(text);
    if (json case {'choices': [{'message': final Map<String, dynamic> message}, ...]}) {
      return AiReply(
        message: AiMessage(
          role: AiRole.assistant,
          content: switch (message['content']) {
            final String content => content,
            _ => '',
          },
          toolCalls: _toolCalls(message['tool_calls']),
        ),
        usage: _usage(json['usage']),
      );
    }
    throw const FormatException('The reply has no message');
  }

  List<AiToolCall> _toolCalls(Object? json) => [
    if (json is List<dynamic>)
      for (final call in json)
        if (call case {
          'id': final String id,
          'function': {'name': final String name, 'arguments': final String arguments},
        })
          AiToolCall(id: id, name: name, arguments: arguments)
        else
          throw const FormatException('The reply has an unreadable tool call'),
  ];

  AiUsage _usage(Object? json) => switch (json) {
    {'prompt_tokens': final int input, 'completion_tokens': final int output} => AiUsage(
      inputTokens: input,
      cachedInputTokens: switch (json['prompt_tokens_details']) {
        {'cached_tokens': final int cached} => cached,
        _ => 0,
      },
      outputTokens: output,
    ),
    _ => const AiUsage(),
  };
}
