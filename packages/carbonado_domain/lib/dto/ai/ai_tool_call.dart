// ---------------------------------------------------------------------------
// Budget lookup requested by the model
// ---------------------------------------------------------------------------

class AiToolCall {
  final String id;
  final String name;
  final String arguments;

  const AiToolCall({required this.id, required this.name, required this.arguments});

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'function',
    'function': {'name': name, 'arguments': arguments},
  };
}
