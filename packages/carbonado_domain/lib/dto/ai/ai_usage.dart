// ---------------------------------------------------------------------------
// Tokens used by the model
// ---------------------------------------------------------------------------

class AiUsage {
  final int inputTokens;
  final int cachedInputTokens;
  final int outputTokens;

  const AiUsage({this.inputTokens = 0, this.cachedInputTokens = 0, this.outputTokens = 0});

  AiUsage operator +(AiUsage other) => AiUsage(
    inputTokens: inputTokens + other.inputTokens,
    cachedInputTokens: cachedInputTokens + other.cachedInputTokens,
    outputTokens: outputTokens + other.outputTokens,
  );
}
