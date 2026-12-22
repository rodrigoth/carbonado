// ---------------------------------------------------------------------------
// Retention of the questions and answers by a provider
// ---------------------------------------------------------------------------

enum AiRetention { zeroByDefault, zeroOnRequest }

// ---------------------------------------------------------------------------
// Providers of the AI chat
// ---------------------------------------------------------------------------

enum AiProvider {
  scaleway(
    label: 'Scaleway',
    apiUrl: 'https://api.scaleway.ai/v1',
    pricesUrl: 'https://www.scaleway.com/en/pricing/model-as-a-service/',
    retention: AiRetention.zeroByDefault,
    policyUrl: 'https://www.scaleway.com/en/docs/generative-apis/security/data-privacy/',
    policyCheckedOn: '2026-12-22',
  ),
  ovhcloud(
    label: 'OVHcloud',
    apiUrl: 'https://oai.endpoints.kepler.ai.cloud.ovh.net/v1',
    pricesUrl: 'https://www.ovhcloud.com/en/public-cloud/ai-endpoints/catalog/',
    retention: AiRetention.zeroByDefault,
    policyUrl: 'https://docs.ovhcloud.com/en/guides/public-cloud/ai-machine-learning/ai-endpoints-capabilities',
    policyCheckedOn: '2026-12-22',
  ),
  mistral(
    label: 'Mistral',
    apiUrl: 'https://api.mistral.ai/v1',
    pricesUrl: 'https://mistral.ai/pricing/',
    retention: AiRetention.zeroOnRequest,
    policyUrl: 'https://legal.mistral.ai/terms/privacy-policy',
    policyCheckedOn: '2026-12-22',
  );

  final String label;
  final String apiUrl;
  final String pricesUrl;
  final AiRetention retention;
  final String policyUrl;
  final String policyCheckedOn;

  const AiProvider({
    required this.label,
    required this.apiUrl,
    required this.pricesUrl,
    required this.retention,
    required this.policyUrl,
    required this.policyCheckedOn,
  });

  String get chatUrl => '$apiUrl/chat/completions';

  String get modelsUrl => '$apiUrl/models';

  static List<String> get names => [for (final provider in values) provider.name];
}
