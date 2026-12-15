import 'dart:convert';
import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/config/groq_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/food.dart';

/// Reads the user's own key, if they added one in Settings.
typedef ApiKeyReader = Future<String> Function();

class FoodRemoteDataSource {
  final ApiService _api;
  final String? _apiKeyOverride;
  final ApiKeyReader? _readStoredKey;

  /// [apiKey] overrides every other source, which is what tests use.
  /// [storedKey] is the user's own key from Settings; when it is empty the
  /// value compiled in with `--dart-define=GROQ_API_KEY=...` is used.
  FoodRemoteDataSource(this._api, {String? apiKey, ApiKeyReader? storedKey})
    : _apiKeyOverride = apiKey,
      _readStoredKey = storedKey;

  Future<String> _resolveApiKey() async {
    if (_apiKeyOverride != null) return _apiKeyOverride;
    final stored = await _readStoredKey?.call() ?? '';
    return stored.isNotEmpty ? stored : GroqConfig.apiKey;
  }

  /// The model sometimes returns numbers as strings like "120 kcal".
  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    final match = RegExp(r'-?\d+(\.\d+)?').firstMatch(value?.toString() ?? '');
    return match == null ? 0.0 : double.parse(match.group(0)!);
  }

  /// The weight the model thinks it sees, clamped to something a plate holds.
  static double _portionGrams(dynamic value) {
    final grams = _toDouble(value);
    if (grams < 1) return 100;
    return grams.clamp(1, 2000);
  }

  Future<Either<Failure, Food>> detectFoodAndCalories(File imageFile) async {
    try {
      if (!imageFile.existsSync()) {
        return left(CacheFailure('File not found', cause: imageFile.path));
      }

      final apiKey = await _resolveApiKey();
      if (apiKey.isEmpty) {
        return left(
          const MissingApiKeyFailure(
            'Missing GROQ_API_KEY: add your own key in Settings, or build with '
            '--dart-define=GROQ_API_KEY=...',
          ),
        );
      }

      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final response = await _api.postJson(
        Uri.parse(GroqConfig.chatCompletionsUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: {
          'model': GroqConfig.model,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
                {'type': 'text', 'text': GroqConfig.foodExtractionPrompt},
              ],
            },
          ],
          'max_tokens': GroqConfig.maxTokens,
        },
      );

      return response.flatMap((data) {
        try {
          final output = data['choices']?[0]?['message']?['content'];
          if (output is! String) {
            return left(NetworkFailure('Invalid API response', cause: data));
          }

          final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(output);
          if (match == null) {
            return left(
              NetworkFailure('No JSON found in response', cause: output),
            );
          }

          final foodData = jsonDecode(match.group(0)!);
          if (foodData is! Map) {
            return left(NetworkFailure('Invalid JSON in response', cause: output));
          }

          final portion = _portionGrams(foodData['portionGrams']);

          /// Nutrition for the portion in the photo. Per-100g values are
          /// scaled to the portion; plain values are used as they are, which
          /// keeps an older answer shape working.
          double forPortion(String per100Key, String plainKey) {
            final per100 = foodData[per100Key];
            if (per100 != null) return _toDouble(per100) * portion / 100;
            return _toDouble(foodData[plainKey]);
          }

          return right(
            Food(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: (foodData['name']?.toString().trim().isNotEmpty ?? false)
                  ? foodData['name'].toString().trim()
                  : 'Unknown food',
              calories: forPortion('caloriesPer100g', 'calories'),
              protein: forPortion('proteinPer100g', 'protein'),
              carbs: forPortion('carbsPer100g', 'carbs'),
              fat: forPortion('fatPer100g', 'fat'),
              quantity: portion,
              timestamp: DateTime.now(),
            ),
          );
        } catch (e) {
          return left(NetworkFailure('Failed to parse API response', cause: e));
        }
      });
    } catch (e) {
      return left(NetworkFailure('Failed to detect food', cause: e));
    }
  }
}
