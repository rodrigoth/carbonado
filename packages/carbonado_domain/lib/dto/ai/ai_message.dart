import 'package:carbonado_domain/dto/ai/ai_tool_call.dart';

// ---------------------------------------------------------------------------
// Message of an AI conversation
// ---------------------------------------------------------------------------

enum AiRole { system, user, assistant, tool }

class AiMessage {
  final AiRole role;
  final String content;
  final List<AiToolCall> toolCalls;
  final String? toolCallId;
  final String? reasoningContent;

  const AiMessage({
    required this.role,
    required this.content,
    this.toolCalls = const [],
    this.toolCallId,
    this.reasoningContent,
  });

  Map<String, dynamic> toJson() => {
    'role': role.name,
    'content': content,
    if (toolCalls.isNotEmpty) 'tool_calls': [for (final call in toolCalls) call.toJson()],
    'tool_call_id': ?toolCallId,
    'reasoning_content': ?reasoningContent,
  };
}
