import '../../../calories/domain/entities/food.dart';

/// One product from Open Food Facts, with the nutrition the database stores
/// per 100 g.
class ProductNutrition {
  final String barcode;
  final String name;
  final String? brand;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;

  const ProductNutrition({
    required this.barcode,
    required this.name,
    this.brand,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
  });

  String get displayName {
    final label = brand == null || brand!.isEmpty ? name : '$brand $name';
    return label.trim();
  }

  /// The product as a loggable meal of [grams], which is what the user eats.
  Food toFood({double grams = 100, DateTime? timestamp}) {
    final factor = grams / 100;
    return Food(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: displayName.isEmpty ? 'Product $barcode' : displayName,
      calories: caloriesPer100g * factor,
      protein: proteinPer100g * factor,
      carbs: carbsPer100g * factor,
      fat: fatPer100g * factor,
      quantity: grams,
      timestamp: timestamp ?? DateTime.now(),
    );
  }
}
