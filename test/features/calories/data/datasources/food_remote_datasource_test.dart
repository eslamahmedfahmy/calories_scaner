import 'dart:convert';
import 'dart:io';

import 'package:cal_scanner/core/config/groq_config.dart';
import 'package:cal_scanner/core/network/api_service.dart';
import 'package:cal_scanner/features/calories/data/datasources/food_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory tempDir;
  late File image;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('cal_remote_test');
    image = File('${tempDir.path}/meal.jpg')..writeAsBytesSync([1, 2, 3, 4]);
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  String groqBody(String content) => jsonEncode({
    'choices': [
      {
        'message': {'content': content},
      },
    ],
  });

  FoodRemoteDataSource build(
    Future<http.Response> Function(http.Request request) handler, {
    String apiKey = 'test-key',
  }) => FoodRemoteDataSource(ApiService(MockClient(handler)), apiKey: apiKey);

  test('parses the model answer into a Food', () async {
    final remote = build(
      (_) async => http.Response(
        groqBody(
          '{"name":"Chicken shawarma","calories":"520 kcal","protein":30,"carbs":45,"fat":22}',
        ),
        200,
      ),
    );

    final result = await remote.detectFoodAndCalories(image);

    final food = result.getOrElse(
      (failure) => throw StateError('expected a food, got $failure'),
    );
    expect(food.name, 'Chicken shawarma');
    expect(food.calories, 520);
    expect(food.protein, 30);
    expect(food.carbs, 45);
    expect(food.fat, 22);
  });

  test('sends the configured endpoint, model, prompt and key', () async {
    late http.Request sent;
    final remote = build((request) async {
      sent = request;
      return http.Response(groqBody('{"name":"Rice","calories":130}'), 200);
    });

    await remote.detectFoodAndCalories(image);

    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(sent.url.toString(), GroqConfig.chatCompletionsUrl);
    expect(sent.headers['Authorization'], 'Bearer test-key');
    expect(body['model'], GroqConfig.model);
    expect(body['max_tokens'], GroqConfig.maxTokens);
    final content = (body['messages'] as List).first['content'] as List;
    expect(content[1]['text'], GroqConfig.foodExtractionPrompt);
  });

  test('fails without an API key', () async {
    final remote = build(
      (_) async => http.Response(groqBody('{"name":"Rice"}'), 200),
      apiKey: '',
    );

    final result = await remote.detectFoodAndCalories(image);

    expect(
      result.fold((failure) => failure.message, (_) => 'unexpected food'),
      contains('GROQ_API_KEY'),
    );
  });

  test('fails when the image file is missing', () async {
    final remote = build(
      (_) async => http.Response(groqBody('{"name":"Rice"}'), 200),
    );

    final result = await remote.detectFoodAndCalories(
      File('${tempDir.path}/missing.jpg'),
    );

    expect(
      result.fold((failure) => failure.message, (_) => 'unexpected food'),
      'File not found',
    );
  });

  test('fails on a non-2xx answer', () async {
    final remote = build((_) async => http.Response('rate limited', 429));

    final result = await remote.detectFoodAndCalories(image);

    expect(
      result.fold((failure) => failure.message, (_) => 'unexpected food'),
      contains('429'),
    );
  });

  test('fails when the answer holds no JSON', () async {
    final remote = build(
      (_) async => http.Response(groqBody('I cannot see a meal here'), 200),
    );

    final result = await remote.detectFoodAndCalories(image);

    expect(
      result.fold((failure) => failure.message, (_) => 'unexpected food'),
      'No JSON found in response',
    );
  });
}
