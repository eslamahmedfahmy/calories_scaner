import 'dart:convert';

import 'package:cal_scanner/features/barcode/data/openfoodfacts_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A trimmed copy of a real Open Food Facts v3 answer.
String v3Body({
  String name = 'Nutella',
  String brands = 'Ferrero, Nutella',
  Map<String, dynamic>? nutriments,
}) => jsonEncode({
  'code': '3017620422003',
  'errors': [],
  'product': {
    'code': '3017620422003',
    'product_name': name,
    'brands': brands,
    'nutriments':
        nutriments ??
        {
          'energy-kcal_100g': 539,
          'energy-kj_100g': 2252,
          'proteins_100g': 6.3,
          'carbohydrates_100g': 57.5,
          'fat_100g': 30.9,
        },
  },
});

void main() {
  OpenFoodFactsClient build(
    Future<http.Response> Function(http.Request request) handler,
  ) => OpenFoodFactsClient(MockClient(handler));

  test('reads a product and its nutrition per 100 g', () async {
    final client = build((_) async => http.Response(v3Body(), 200));

    final product = (await client.lookup('3017620422003')).getOrElse(
      (failure) => throw StateError('expected a product, got $failure'),
    );

    expect(product.name, 'Nutella');
    expect(product.brand, 'Ferrero');
    expect(product.displayName, 'Ferrero Nutella');
    expect(product.caloriesPer100g, 539);
    expect(product.proteinPer100g, 6.3);
    expect(product.carbsPer100g, 57.5);
    expect(product.fatPer100g, 30.9);
  });

  test('sends the User-Agent the Open Food Facts docs ask for', () async {
    late http.Request sent;
    final client = build((request) async {
      sent = request;
      return http.Response(v3Body(), 200);
    });

    await client.lookup('3017620422003');

    expect(sent.headers['User-Agent'], OpenFoodFactsClient.userAgent);
    expect(OpenFoodFactsClient.userAgent, contains('('));
    expect(sent.url.toString(), contains('/api/v3/product/3017620422003.json'));
  });

  test('falls back to the kilojoule figure when kcal is missing', () async {
    final client = build(
      (_) async => http.Response(
        v3Body(
          nutriments: {
            'energy-kj_100g': 2252,
            'proteins_100g': 6.3,
            'carbohydrates_100g': 57.5,
            'fat_100g': 30.9,
          },
        ),
        200,
      ),
    );

    final product = (await client.lookup('3017620422003')).getOrElse(
      (failure) => throw StateError('expected a product, got $failure'),
    );

    expect(product.caloriesPer100g, closeTo(538.2, 0.5));
  });

  test('a product with no nutrition is an honest failure', () async {
    final client = build(
      (_) async => http.Response(v3Body(nutriments: {}), 200),
    );

    final result = await client.lookup('3017620422003');

    expect(result.isLeft(), isTrue);
    expect(
      result.fold((failure) => failure.message, (_) => ''),
      contains('no calorie value'),
    );
  });

  test('an unknown barcode says so', () async {
    final client = build(
      (_) async => http.Response('{"code":"00000000","errors":[]}', 200),
    );

    final result = await client.lookup('0000000000000');

    expect(
      result.fold((failure) => failure.message, (_) => ''),
      contains('no product'),
    );
  });

  test(
    'a barcode that is not a barcode is rejected before the network',
    () async {
      var called = false;
      final client = build((_) async {
        called = true;
        return http.Response(v3Body(), 200);
      });

      final result = await client.lookup('hello');

      expect(result.isLeft(), isTrue);
      expect(called, isFalse);
    },
  );

  test('a product scales to the portion the user ate', () async {
    final client = build((_) async => http.Response(v3Body(), 200));

    final product = (await client.lookup('3017620422003')).getOrElse(
      (failure) => throw StateError('expected a product, got $failure'),
    );
    final food = product.toFood(grams: 30);

    expect(food.quantity, 30);
    expect(food.calories, closeTo(161.7, 0.01));
    expect(food.name, 'Ferrero Nutella');
  });
}
