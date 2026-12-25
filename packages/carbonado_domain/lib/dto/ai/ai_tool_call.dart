// ---------------------------------------------------------------------------
// Budget lookup requested by the model
// ---------------------------------------------------------------------------

class AiToolCall {
  final String id;
  final String name;
  final String arguments;
  final Object? extraContent;

  const AiToolCall({required this.id, required this.name, required this.arguments, this.extraContent});

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'function',
    'function': {'name': name, 'arguments': arguments},
    'extra_content': ?extraContent,
  };
}
