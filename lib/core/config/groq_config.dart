/// Groq settings for food detection: endpoint, model, token budget and the
/// prompt all live here, so changing any of them is an edit to this file and
/// not to request code.
class GroqConfig {
  GroqConfig._();

  /// Read at build time: `--dart-define=GROQ_API_KEY=...`
  static const String apiKey = String.fromEnvironment('GROQ_API_KEY');

  static const String chatCompletionsUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String model = 'meta-llama/llama-4-scout-17b-16e-instruct';

  static const int maxTokens = 200;

  static const String foodExtractionPrompt =
      'Analyze this image and identify the food. '
      'Estimate its calories, protein, carbs, and fat. '
      'Return JSON only, no markdown, no explanation, in this exact format: '
      '{"name": "food name", "calories": 100, "protein": 10, "carbs": 20, "fat": 5}';
}
