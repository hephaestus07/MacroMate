import 'package:macromate/data/models/food_item.dart';
import 'package:macromate/data/models/nutrition.dart';
import 'package:macromate/data/models/meal_type.dart';

class DiaryEntry {
  final FoodItem food;
  final MealType meal;
  final double grams;
  final DateTime date;

  const DiaryEntry({
    required this.food,
    required this.meal,
    required this.grams,
    required this.date,
  });

  Nutrition get nutritionTotal {
    return food.per100g.scale(grams / 100.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'food': food.toMap(),
      'meal': meal.key,
      'grams': grams,
      'date': date.toIso8601String(),
    };
  }

  static DiaryEntry fromMap(Map map) {
    // Safely convert nested maps
    final foodMap = map['food'];
    final foodData = foodMap is Map
        ? Map<String, dynamic>.from(foodMap)
        : <String, dynamic>{};

    return DiaryEntry(
      food: FoodItem.fromMap(foodData),
      meal: MealTypeExtension.fromKey(map['meal'] as String? ?? 'lunch'),
      grams: (map['grams'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.parse(map['date'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}

