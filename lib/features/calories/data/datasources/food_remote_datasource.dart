import 'dart:convert';
import 'dart:io';

import 'package:fpdart/fpdart.dart';

import '../../../../core/config/groq_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/food.dart';

class FoodRemoteDataSource {
  final ApiService _api;
  final String _apiKey;

  /// [apiKey] overrides the value compiled in with
  /// `--dart-define=GROQ_API_KEY=...`, which is what tests use.
  FoodRemoteDataSource(this._api, {String? apiKey})
    : _apiKey = apiKey ?? GroqConfig.apiKey;

  /// The model sometimes returns numbers as strings like "120 kcal".
  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    final match = RegExp(r'-?\d+(\.\d+)?').firstMatch(value?.toString() ?? '');
    return match == null ? 0.0 : double.parse(match.group(0)!);
  }

  Future<Either<Failure, Food>> detectFoodAndCalories(File imageFile) async {
    try {
      if (!imageFile.existsSync()) {
        return left(CacheFailure('File not found', cause: imageFile.path));
      }
      if (_apiKey.isEmpty) {
        return left(
          const NetworkFailure(
            'Missing GROQ_API_KEY (run with --dart-define=GROQ_API_KEY=...)',
          ),
        );
      }

      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final response = await _api.postJson(
        Uri.parse(GroqConfig.chatCompletionsUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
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

          return right(
            Food(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: (foodData['name']?.toString().trim().isNotEmpty ?? false)
                  ? foodData['name'].toString().trim()
                  : 'Unknown food',
              calories: _toDouble(foodData['calories']),
              protein: _toDouble(foodData['protein']),
              carbs: _toDouble(foodData['carbs']),
              fat: _toDouble(foodData['fat']),
              quantity: 100.0,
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
