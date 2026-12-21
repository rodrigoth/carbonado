import 'package:carbonado_domain/dto/ai/ai_usage.dart';

// ---------------------------------------------------------------------------
// Answer to one question
// ---------------------------------------------------------------------------

class AiAnswer {
  final String text;
  final AiUsage usage;

  const AiAnswer({required this.text, required this.usage});
}
