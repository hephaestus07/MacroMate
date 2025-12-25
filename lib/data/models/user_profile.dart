import 'dart:math' as math;

enum Gender { male, female }

enum ActivityLevel {
  sedentary, // 1.2
  light, // 1.375
  moderate, // 1.55
  active, // 1.725
  veryActive, // 1.9
}

enum GoalType {
  lose, // -300
  maintain, // 0
  gain, // +300
}

class UserProfile {
  final double weightKg;
  final double heightCm;
  final int age;
  final Gender gender;
  final ActivityLevel activityLevel;
  final GoalType goal;
  final double? dailyCalorieTargetOverride;

  const UserProfile({
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.gender,
    required this.activityLevel,
    required this.goal,
    this.dailyCalorieTargetOverride,
  });

  // --- PERSISTENCE ---

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'heightCm': heightCm,
      'age': age,
      'gender': gender.index,
      'activityLevel': activityLevel.index,
      'goal': goal.index,
      'dailyCalorieTargetOverride': dailyCalorieTargetOverride,
    };
  }

  static UserProfile fromMap(Map<String, dynamic> map) {
    return UserProfile(
      weightKg: (map['weightKg'] as num).toDouble(),
      heightCm: (map['heightCm'] as num).toDouble(),
      age: (map['age'] as num).toInt(),
      gender: Gender.values[(map['gender'] as int).clamp(0, Gender.values.length - 1)],
      activityLevel: ActivityLevel.values[(map['activityLevel'] as int).clamp(0, ActivityLevel.values.length - 1)],
      goal: GoalType.values[(map['goal'] as int).clamp(0, GoalType.values.length - 1)],
      dailyCalorieTargetOverride: map['dailyCalorieTargetOverride'] != null
          ? (map['dailyCalorieTargetOverride'] as num).toDouble()
          : null,
    );
  }

  // --- COMPUTATIONS ---

  double get bmr {
    // Mifflin-St Jeor Equation
    double base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    if (gender == Gender.male) {
      return base + 5;
    } else {
      return base - 161;
    }
  }

  double get activityMultiplier {
    switch (activityLevel) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.veryActive:
        return 1.9;
    }
  }

  double get goalAdjustment {
    switch (goal) {
      case GoalType.lose:
        return -300;
      case GoalType.maintain:
        return 0;
      case GoalType.gain:
        return 300;
    }
  }

  double get dailyCaloriesComputed {
    double tdee = bmr * activityMultiplier;
    return tdee + goalAdjustment;
  }

  double get dailyCalories {
    if (dailyCalorieTargetOverride != null) {
      return dailyCalorieTargetOverride!;
    }
    return dailyCaloriesComputed;
  }

  // --- MACROS ---

  double get targetProteinG {
    // 2.0g per kg of bodyweight
    return 2.0 * weightKg;
  }

  double get targetFatG {
    // 0.9g per kg of bodyweight
    return 0.9 * weightKg;
  }

  double get targetCarbsG {
    // Leftover calories
    final proteinCals = targetProteinG * 4;
    final fatCals = targetFatG * 9;
    final remainingCals = dailyCalories - (proteinCals + fatCals);
    final carbs = remainingCals / 4;
    return math.max(0, carbs);
  }

  UserProfile copyWith({
    double? weightKg,
    double? heightCm,
    int? age,
    Gender? gender,
    ActivityLevel? activityLevel,
    GoalType? goal,
    double? dailyCalorieTargetOverride,
  }) {
    return UserProfile(
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      dailyCalorieTargetOverride: dailyCalorieTargetOverride // if null is passed, we might want to clear it, but usually copyWith keeps existing if null.
          // To allow clearing, we'd need a schematic, but for now standard copyWith behavior:
          ?? this.dailyCalorieTargetOverride,
    );
  }
}
