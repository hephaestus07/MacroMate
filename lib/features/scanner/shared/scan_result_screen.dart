import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macromate/data/models/food_item.dart';
import 'package:macromate/data/models/nutrition.dart';
import 'package:macromate/data/models/meal_type.dart';
import 'package:macromate/data/models/diary_entry.dart';
import 'package:macromate/features/diary/diary_controller.dart';

class ScanResultScreen extends ConsumerStatefulWidget {
  final dynamic arguments;

  const ScanResultScreen({
    super.key,
    this.arguments,
  });

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  MealType _selectedMeal = MealType.lunch;
  final TextEditingController _gramsController = TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    _gramsController.addListener(_updatePreview);
  }

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  void _updatePreview() {
    setState(() {});
  }

  Nutrition _calculateNutrition() {
    final item = widget.arguments as FoodItem?;
    if (item == null) {
      return const Nutrition(calories: 0, protein: 0, carbs: 0, fat: 0);
    }
    final grams = double.tryParse(_gramsController.text) ?? 0;
    return item.per100g.scale(grams / 100.0);
  }

  void _addToDiary() {
    final item = widget.arguments as FoodItem?;
    if (item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No product data available')),
      );
      return;
    }

    final gramsText = _gramsController.text.trim();
    final grams = double.tryParse(gramsText);

    if (grams == null || grams <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid grams')),
      );
      return;
    }

    final entry = DiaryEntry(
      food: item,
      meal: _selectedMeal,
      grams: grams,
      date: DateTime.now(),
    );

    ref.read(diaryProvider.notifier).addEntry(entry);

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.arguments as FoodItem?;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Scan Result'),
        ),
        body: const Center(
          child: Text('No product data available'),
        ),
      );
    }

    final previewNutrition = _calculateNutrition();
    final grams = double.tryParse(_gramsController.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Result'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product name
            Text(
              item.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Nutrition per 100g
            const Text(
              'Nutrition per 100g:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            _buildNutritionRow('Calories', '${item.per100g.calories.toStringAsFixed(0)} kcal'),
            const SizedBox(height: 8),
            _buildNutritionRow('Protein', '${item.per100g.protein.toStringAsFixed(1)} g'),
            const SizedBox(height: 8),
            _buildNutritionRow('Carbs', '${item.per100g.carbs.toStringAsFixed(1)} g'),
            const SizedBox(height: 8),
            _buildNutritionRow('Fat', '${item.per100g.fat.toStringAsFixed(1)} g'),
            const SizedBox(height: 32),
            // Meal selection
            const Text(
              'Meal:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<MealType>(
              value: _selectedMeal,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: MealType.values.map((meal) {
                return DropdownMenuItem(
                  value: meal,
                  child: Text(meal.label),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedMeal = value;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            // Grams input
            const Text(
              'Grams:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _gramsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter grams',
                suffixText: 'g',
              ),
            ),
            const SizedBox(height: 16),
            // Preview nutrition for entered grams
            if (grams > 0) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'For ${grams.toStringAsFixed(0)} g:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildPreviewRow('Calories', '${previewNutrition.calories.toStringAsFixed(0)} kcal'),
                    _buildPreviewRow('Protein', '${previewNutrition.protein.toStringAsFixed(1)} g'),
                    _buildPreviewRow('Carbs', '${previewNutrition.carbs.toStringAsFixed(1)} g'),
                    _buildPreviewRow('Fat', '${previewNutrition.fat.toStringAsFixed(1)} g'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            // Add to Diary button
            ElevatedButton.icon(
              onPressed: _addToDiary,
              icon: const Icon(Icons.add),
              label: const Text('Add to Diary'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

