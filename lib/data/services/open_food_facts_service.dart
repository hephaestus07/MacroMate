import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:macromate/data/models/food_item.dart';
import 'package:macromate/data/models/nutrition.dart';

class OpenFoodFactsService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';

  Future<FoodItem?> fetchByBarcode(String code) async {
    try {
      final url = Uri.parse('$_baseUrl/$code.json');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        return null;
      }

      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      
      if (jsonData['status'] != 1 || !jsonData.containsKey('product')) {
        return null;
      }

      final product = jsonData['product'] as Map<String, dynamic>;
      final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};

      // Extract product name
      final productName = product['product_name'] as String? ??
          product['generic_name'] as String? ??
          'Unknown product';

      // Extract nutriments per 100g, defaulting to 0.0 if missing
      final calories = _parseDouble(nutriments['energy-kcal_100g']) ?? 0.0;
      final protein = _parseDouble(nutriments['proteins_100g']) ?? 0.0;
      final carbs = _parseDouble(nutriments['carbohydrates_100g']) ?? 0.0;
      final fat = _parseDouble(nutriments['fat_100g']) ?? 0.0;

      final nutrition = Nutrition(
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
      );

      return FoodItem(
        name: productName,
        per100g: nutrition,
        barcode: code,
      );
    } catch (e) {
      return null;
    }
  }

  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }
}



