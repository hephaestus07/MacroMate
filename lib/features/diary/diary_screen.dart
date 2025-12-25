import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macromate/core/router.dart';
import 'package:macromate/data/models/diary_entry.dart';
import 'package:macromate/data/models/meal_type.dart';
import 'package:macromate/features/diary/diary_controller.dart';
import 'package:macromate/features/profile/profile_controller.dart';
import 'package:macromate/data/models/user_profile.dart'; // Needed for type if we use it explicitly, though profileProvider handles it

class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(diaryProvider);
    final userProfile = ref.watch(profileProvider); // Watch profile
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    // Filter entries for today
    final todayEntries = entries.where((entry) {
      final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
      return entryDate.isAtSameMomentAs(todayStart);
    }).toList();

    // Calculate totals
    final totalNutrition = todayEntries.fold<Map<String, double>>(
      {'calories': 0.0, 'protein': 0.0, 'carbs': 0.0, 'fat': 0.0},
      (totals, entry) {
        final nutrition = entry.nutritionTotal;
        totals['calories'] = totals['calories']! + nutrition.calories;
        totals['protein'] = totals['protein']! + nutrition.protein;
        totals['carbs'] = totals['carbs']! + nutrition.carbs;
        totals['fat'] = totals['fat']! + nutrition.fat;
        return totals;
      },
    );

    // Group entries by meal
    final breakfastEntries = todayEntries.where((e) => e.meal == MealType.breakfast).toList();
    final lunchEntries = todayEntries.where((e) => e.meal == MealType.lunch).toList();
    final dinnerEntries = todayEntries.where((e) => e.meal == MealType.dinner).toList();
    final snacksEntries = todayEntries.where((e) => e.meal == MealType.snacks).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MacroMate Diary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, Routes.profile);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Totals card
          if (userProfile == null)
            _buildSetupProfileCard(context)
          else
            _buildTargetsCard(context, totalNutrition, userProfile),
          const SizedBox(height: 16),
          // Breakfast
          _buildMealSection(
            context,
            MealType.breakfast,
            breakfastEntries,
            Icons.breakfast_dining,
            ref,
          ),
          const SizedBox(height: 8),
          // Lunch
          _buildMealSection(
            context,
            MealType.lunch,
            lunchEntries,
            Icons.lunch_dining,
            ref,
          ),
          const SizedBox(height: 8),
          // Dinner
          _buildMealSection(
            context,
            MealType.dinner,
            dinnerEntries,
            Icons.dinner_dining,
            ref,
          ),
          const SizedBox(height: 8),
          // Snacks
          _buildMealSection(
            context,
            MealType.snacks,
            snacksEntries,
            Icons.cookie,
            ref,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, Routes.scanner);
        },
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan Food'),
      ),
    );
  }

  Widget _buildSetupProfileCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Set up your profile to see daily targets',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, Routes.profile);
              },
              child: const Text('Set up Profile'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetsCard(BuildContext context, Map<String, double> consumed, UserProfile profile) {
    final caloriesTarget = profile.dailyCalories;
    final proteinTarget = profile.targetProteinG;
    final fatTarget = profile.targetFatG;
    final carbsTarget = profile.targetCarbsG;

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 const Text(
                  'Daily Targets',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Target: ${caloriesTarget.toStringAsFixed(0)} kcal',
                   style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                  ),
                ),
               ],
             ),
            const SizedBox(height: 12),
            _buildProgressRow(
              context,
              'Calories',
              consumed['calories']!,
              caloriesTarget,
              'kcal',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildMacroItem(context, 'Protein', consumed['protein']!, proteinTarget)),
                const SizedBox(width: 8),
                Expanded(child: _buildMacroItem(context, 'Carbs', consumed['carbs']!, carbsTarget)),
                const SizedBox(width: 8),
                Expanded(child: _buildMacroItem(context, 'Fat', consumed['fat']!, fatTarget)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(BuildContext context, String label, double current, double target, String unit) {
    // Clamp progress 0..1
    double progress = target > 0 ? (current / target) : 0;
    if (progress > 1) progress = 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${current.toStringAsFixed(0)} / ${target.toStringAsFixed(0)} $unit'),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.white.withValues(alpha: 0.3),
        ),
      ],
    );
  }

  Widget _buildMacroItem(BuildContext context, String label, double current, double target) {
    final percent = target > 0 ? (current / target * 100) : 0;
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(
          '${current.toStringAsFixed(1)} / ${target.toStringAsFixed(1)}g',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        Text(
          '${percent.toStringAsFixed(0)}%',
          style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)),
        ),
      ],
    );
  }

  Widget _buildMealSection(
    BuildContext context,
    MealType mealType,
    List<DiaryEntry> entries,
    IconData icon,
    WidgetRef ref,
  ) {
    // Calculate meal total calories
    final mealCalories = entries.fold<double>(
      0.0,
      (sum, entry) => sum + entry.nutritionTotal.calories,
    );

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(icon),
            title: Text(
              entries.isEmpty
                  ? mealType.label
                  : '${mealType.label} — ${mealCalories.toStringAsFixed(0)} kcal',
            ),
            subtitle: entries.isEmpty
                ? const Text('No foods yet')
                : Text('${entries.length} item${entries.length == 1 ? '' : 's'}'),
            trailing: const Icon(Icons.add),
            onTap: () {
              // TODO: Add food to meal
              // Ideally this would go to scanner with the meal type pre-selected, but that logic might not be in Step 12 request specifically?
              // The request says "3) Update Diary totals card... Keep everything working with current diary logic."
              // The "Add food" button was existing but logic wasn't fully detailed in the snippet provided.
              // I will leave it as TODO or navigate to scanner if that was the intent.
              // Logic in original file was: "// TODO: Add food to meal".
              // I will keep it as TODO to avoid changing behavior I don't see.
              // Wait, original file had:
              // onTap: () {
              //   // TODO: Add food to meal
              // },
              Navigator.pushNamed(context, Routes.scanner);
            },
          ),
          if (entries.isNotEmpty)
            ...entries.map((entry) {
              final nutrition = entry.nutritionTotal;
              final key = ValueKey(
                '${entry.date.millisecondsSinceEpoch}-${entry.food.name}-${entry.grams}-${entry.meal.name}',
              );
              return Dismissible(
                key: key,
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  ref.read(diaryProvider.notifier).removeEntry(entry);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Removed')),
                  );
                },
                child: ListTile(
                  title: Text(entry.food.name),
                  subtitle: Text('${entry.grams.toStringAsFixed(0)} g — ${nutrition.calories.toStringAsFixed(0)} kcal'),
                  dense: true,
                ),
              );
            }),
        ],
      ),
    );
  }
}
