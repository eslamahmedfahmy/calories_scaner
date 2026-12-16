/// Groq settings for food detection: endpoint, model, token budget and the
/// prompt all live here, so changing any of them is an edit to this file and
/// not to request code.
class GroqConfig {
  GroqConfig._();

  /// Read at build time: `--dart-define=GROQ_API_KEY=...`
  ///
  /// Optional. A user can add their own key in Settings instead, and that key
  /// takes precedence over this one.
  static const String apiKey = String.fromEnvironment('GROQ_API_KEY');

  /// Where a user gets a free key.
  static const String apiKeyPageUrl = 'https://console.groq.com/keys';

  static const String chatCompletionsUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String model = 'meta-llama/llama-4-scout-17b-16e-instruct';

  static const int maxTokens = 300;

  /// Asks for the portion as well as the food, and for nutrition per 100 g so
  /// the app can rescale the estimate when the user corrects the portion.
  static const String foodExtractionPrompt =
      'Analyze this photo of a meal. Identify the food and estimate how much of '
      'it is on the plate. Return JSON only, no markdown, no explanation, in '
      'this exact shape: {"name": "food name", "portionGrams": 250, '
      '"caloriesPer100g": 120, "proteinPer100g": 6, "carbsPer100g": 14, '
      '"fatPer100g": 4}. "portionGrams" is the weight of the food you can see, '
      'in grams. The four per-100g numbers are the nutrition of that food per '
      '100 grams.';
}
