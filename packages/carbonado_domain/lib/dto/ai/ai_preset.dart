// ---------------------------------------------------------------------------
// Names and URLs of known AI providers
// ---------------------------------------------------------------------------

enum AiPreset {
  anthropic(label: 'Anthropic', url: 'https://api.anthropic.com/v1'),
  cerebras(label: 'Cerebras', url: 'https://api.cerebras.ai/v1'),
  deepSeek(label: 'DeepSeek', url: 'https://api.deepseek.com/v1'),
  fireworks(label: 'Fireworks AI', url: 'https://api.fireworks.ai/inference/v1'),
  gemini(label: 'Google Gemini', url: 'https://generativelanguage.googleapis.com/v1beta/openai'),
  groq(label: 'Groq', url: 'https://api.groq.com/openai/v1'),
  huggingFace(label: 'Hugging Face', url: 'https://router.huggingface.co/v1'),
  mistral(label: 'Mistral', url: 'https://api.mistral.ai/v1'),
  openAi(label: 'OpenAI', url: 'https://api.openai.com/v1'),
  openRouter(label: 'OpenRouter', url: 'https://openrouter.ai/api/v1'),
  ovhcloud(label: 'OVHcloud', url: 'https://oai.endpoints.kepler.ai.cloud.ovh.net/v1'),
  scaleway(label: 'Scaleway', url: 'https://api.scaleway.ai/v1'),
  together(label: 'Together AI', url: 'https://api.together.xyz/v1'),
  xAi(label: 'xAI', url: 'https://api.x.ai/v1'),
  llamaCpp(label: 'llama.cpp', url: 'http://localhost:8080/v1'),
  lmStudio(label: 'LM Studio', url: 'http://localhost:1234/v1'),
  ollama(label: 'Ollama', url: 'http://localhost:11434/v1');

  final String label;
  final String url;

  const AiPreset({required this.label, required this.url});
}
