class Nutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Nutrition scale(double factor) {
    return Nutrition(
      calories: calories * factor,
      protein: protein * factor,
      carbs: carbs * factor,
      fat: fat * factor,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }

  static Nutrition fromMap(Map map) {
    // Safely handle Map<dynamic, dynamic> from Hive
    final safeMap = map is Map<String, dynamic>
        ? map
        : Map<String, dynamic>.from(map);

    return Nutrition(
      calories: (safeMap['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (safeMap['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (safeMap['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (safeMap['fat'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

