import 'package:carbonado_domain/dto/ai/ai_message.dart';
import 'package:carbonado_domain/dto/ai/ai_usage.dart';

// ---------------------------------------------------------------------------
// Reply to one request to the model
// ---------------------------------------------------------------------------

class AiReply {
  final AiMessage message;
  final AiUsage usage;

  const AiReply({required this.message, required this.usage});
}
