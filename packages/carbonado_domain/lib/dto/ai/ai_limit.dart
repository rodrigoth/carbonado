// ---------------------------------------------------------------------------
// Limits of the AI chat
// ---------------------------------------------------------------------------

enum AiLimit {
  transactions(key: 'ai_transaction_limit', defaultValue: 100, min: 10, max: 1000),
  lookups(key: 'ai_lookup_limit', defaultValue: 20, min: 1, max: 100),
  rounds(key: 'ai_round_limit', defaultValue: 8, min: 1, max: 20),
  seconds(key: 'ai_second_limit', defaultValue: 120, min: 10, max: 600);

  final String key;
  final int defaultValue;
  final int min;
  final int max;

  const AiLimit({required this.key, required this.defaultValue, required this.min, required this.max});

  static List<String> get names => [for (final limit in values) limit.name];
}
