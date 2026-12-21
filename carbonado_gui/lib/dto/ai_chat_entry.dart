import 'package:carbonado_domain/dto/ai/ai_answer.dart';

// ---------------------------------------------------------------------------
// Question and its answer in the AI chat
// ---------------------------------------------------------------------------

class AiChatEntry {
  final String question;
  final AiAnswer answer;

  const AiChatEntry({required this.question, required this.answer});
}
