import 'package:macromate/data/models/nutrition.dart';

class FoodItem {
  final String name;
  final Nutrition per100g;
  final String? barcode;
  final String? imagePath;

  const FoodItem({
    required this.name,
    required this.per100g,
    this.barcode,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'per100g': per100g.toMap(),
      'barcode': barcode,
      'imagePath': imagePath,
    };
  }

  static FoodItem fromMap(Map map) {
    // Safely convert nested nutrition map
    final nutritionMap = map['per100g'];
    final nutritionData = nutritionMap is Map
        ? Map<String, dynamic>.from(nutritionMap)
        : <String, dynamic>{};

    return FoodItem(
      name: map['name'] as String? ?? 'Unknown',
      per100g: Nutrition.fromMap(nutritionData),
      barcode: map['barcode'] as String?,
      imagePath: map['imagePath'] as String?,
    );
  }
}

