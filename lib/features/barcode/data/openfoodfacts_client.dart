import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import '../../../../core/error/failure.dart';
import '../domain/entities/product_nutrition.dart';

/// Looks a barcode up in Open Food Facts.
///
/// The database is free and needs no key. Their docs ask for a custom
/// User-Agent so they can identify the app, and they rate-limit product reads
/// to 15 a minute per IP, which one lookup per scan stays well under.
class OpenFoodFactsClient {
  static const String userAgent =
      'CalAI/1.0.0 (+https://github.com/eslamahmedfahmy/calories_scaner)';
  static const String _baseUrl =
      'https://world.openfoodfacts.org/api/v3/product';

  final http.Client _client;

  OpenFoodFactsClient(this._client);

  static final RegExp _barcodePattern = RegExp(r'^\d{6,14}$');

  static const String _notFound =
      'Open Food Facts has no product with that '
      'barcode yet. You can still log the meal by hand.';

  Future<Either<Failure, ProductNutrition>> lookup(String barcode) async {
    final code = barcode.trim();
    if (!_barcodePattern.hasMatch(code)) {
      return left(
        const NetworkFailure(
          'That does not look like a barcode. It should be '
          'the 8 to 14 digits under the bars.',
        ),
      );
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_baseUrl/$code.json?fields=code,product_name,generic_name,'
              'brands,nutriments',
            ),
            headers: const {
              'User-Agent': userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 404) {
        return left(const NetworkFailure(_notFound));
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return left(
          NetworkFailure('Open Food Facts answered ${response.statusCode}.'),
        );
      }

      final decoded = jsonDecode(response.body);
      final product = decoded is Map ? decoded['product'] : null;
      if (product is! Map) return left(const NetworkFailure(_notFound));

      final nutriments = product['nutriments'];
      if (nutriments is! Map) {
        return left(
          const NetworkFailure('That product has no nutrition values yet.'),
        );
      }

      final calories = _caloriesPer100g(nutriments);
      if (calories == null) {
        return left(
          const NetworkFailure('That product has no calorie value yet.'),
        );
      }

      final name = (product['product_name'] ?? product['generic_name'] ?? '')
          .toString()
          .trim();
      final brand = (product['brands'] ?? '')
          .toString()
          .split(',')
          .first
          .trim();

      return right(
        ProductNutrition(
          barcode: code,
          name: name.isEmpty ? 'Product $code' : name,
          brand: brand.isEmpty ? null : brand,
          caloriesPer100g: calories,
          proteinPer100g: _number(nutriments['proteins_100g']) ?? 0,
          carbsPer100g: _number(nutriments['carbohydrates_100g']) ?? 0,
          fatPer100g: _number(nutriments['fat_100g']) ?? 0,
        ),
      );
    } on TimeoutException {
      return left(
        const NetworkFailure('Open Food Facts took too long to answer.'),
      );
    } catch (e) {
      return left(NetworkFailure('Lookup failed', cause: e));
    }
  }

  /// kcal per 100 g, falling back to the kJ figure the database always has.
  static double? _caloriesPer100g(Map nutriments) {
    final kcal = _number(nutriments['energy-kcal_100g']);
    if (kcal != null) return kcal;
    final kilojoules =
        _number(nutriments['energy-kj_100g']) ??
        _number(nutriments['energy_100g']);
    if (kilojoules != null) return kilojoules / 4.184;
    return null;
  }

  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
