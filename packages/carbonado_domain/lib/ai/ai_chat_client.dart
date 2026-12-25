import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_http.dart';
import 'package:carbonado_domain/ai/ai_lookups.dart';
import 'package:carbonado_domain/dto/ai/ai_message.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/dto/ai/ai_reply.dart';
import 'package:carbonado_domain/dto/ai/ai_tool_call.dart';
import 'package:carbonado_domain/dto/ai/ai_usage.dart';

// ---------------------------------------------------------------------------
// Chat completions in the OpenAI format
// ---------------------------------------------------------------------------

class AiChatClient {
  static const Duration _connectionTimeout = Duration(seconds: 30);

  HttpClient? _http;

  Future<AiReply> send({
    required AiProvider provider,
    required String? apiKey,
    required String model,
    required List<AiMessage> messages,
    required List<AiLookup> lookups,
    required Duration timeout,
  }) async {
    final url = provider.chatUrl;
    final body = jsonEncode({
      'model': model,
      'messages': [for (final message in messages) message.toJson()],
      'tools': [for (final lookup in lookups) lookup.toJson()],
    });
    final secrets = [?apiKey, for (final message in messages) message.content];
    final http = _http = AiHttp.open(_connectionTimeout);
    try {
      return _parse(await _post(http, url, apiKey, body, secrets).timeout(timeout));
    } finally {
      http.close(force: true);
    }
  }

  void abort() => _http?.close(force: true);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<String> _post(HttpClient http, Uri url, String? apiKey, String body, List<String> secrets) async {
    final request = await http.postUrl(url);
    request.headers.contentType = ContentType.json;
    if (apiKey != null) AiHttp.addKey(request, apiKey);
    request.add(utf8.encode(body));
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) throw await AiHttp.failure(response, url, secrets: secrets);
    return utf8.decodeStream(response);
  }

  AiReply _parse(String text) {
    final json = jsonDecode(text);
    if (json case {'choices': [{'message': final Map<String, dynamic> message}, ...]}) {
      return AiReply(
        message: AiMessage(
          role: AiRole.assistant,
          content: _content(message['content']),
          toolCalls: _toolCalls(message['tool_calls']),
          reasoningContent: switch (message['reasoning_content']) {
            final String reasoning => reasoning,
            _ => null,
          },
        ),
        usage: _usage(json['usage']),
      );
    }
    throw const FormatException('The reply has no message');
  }

  String _content(Object? json) => switch (json) {
    final String text => text,
    final List<dynamic> parts => [
      for (final part in parts)
        if (part case {'type': 'text', 'text': final String text}) text,
    ].join(),
    _ => '',
  };

  List<AiToolCall> _toolCalls(Object? json) => [
    if (json is List<dynamic>)
      for (final call in json)
        if (call case {
          'id': final String id,
          'function': {'name': final String name, 'arguments': final String arguments},
        })
          AiToolCall(id: id, name: name, arguments: arguments, extraContent: call['extra_content'])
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
