import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macromate/data/models/user_profile.dart';
import 'package:macromate/features/profile/profile_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;
  late TextEditingController _calorieTargetController;

  Gender _gender = Gender.male;
  ActivityLevel _activityLevel = ActivityLevel.moderate;
  GoalType _goal = GoalType.maintain;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    _ageController = TextEditingController();
    _calorieTargetController = TextEditingController();

    // Check if we have an existing profile and load it
    final existingProfile = ref.read(profileProvider);
    if (existingProfile != null) {
      _weightController.text = existingProfile.weightKg.toString();
      _heightController.text = existingProfile.heightCm.toString();
      _ageController.text = existingProfile.age.toString();
      _gender = existingProfile.gender;
      _activityLevel = existingProfile.activityLevel;
      _goal = existingProfile.goal;
      if (existingProfile.dailyCalorieTargetOverride != null) {
        _calorieTargetController.text = existingProfile.dailyCalorieTargetOverride.toString();
      }
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _calorieTargetController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final double weight = double.parse(_weightController.text);
      final double height = double.parse(_heightController.text);
      final int age = int.parse(_ageController.text);
      double? constantCalorieTarget;

      if (_calorieTargetController.text.isNotEmpty) {
        constantCalorieTarget = double.tryParse(_calorieTargetController.text);
      }

      final newProfile = UserProfile(
        weightKg: weight,
        heightCm: height,
        age: age,
        gender: _gender,
        activityLevel: _activityLevel,
        goal: _goal,
        dailyCalorieTargetOverride: constantCalorieTarget,
      );

      ref.read(profileProvider.notifier).updateProfile(newProfile);

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors in the form')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Biometrics', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _weightController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Weight (kg)'),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Required';
                                final n = double.tryParse(value);
                                if (n == null || n <= 0) return 'Invalid';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _heightController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Height (cm)'),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Required';
                                final n = double.tryParse(value);
                                if (n == null || n <= 0) return 'Invalid';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Age'),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Required';
                                final n = int.tryParse(value);
                                if (n == null || n < 5 || n > 120) return 'Invalid age';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<Gender>(
                              value: _gender,
                              decoration: const InputDecoration(labelText: 'Gender'),
                              items: Gender.values.map((g) {
                                return DropdownMenuItem(
                                  value: g,
                                  child: Text(g.name.toUpperCase()),
                                );
                              }).toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _gender = v);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Goals', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<ActivityLevel>(
                        value: _activityLevel,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Activity Level'),
                        items: ActivityLevel.values.map((a) {
                          String label = a.name;
                          switch (a) {
                            case ActivityLevel.sedentary:
                              label = 'Sedentary (Little/no exercise)';
                            case ActivityLevel.light:
                              label = 'Light (1-3 days/week)';
                            case ActivityLevel.moderate:
                              label = 'Moderate (3-5 days/week)';
                            case ActivityLevel.active:
                              label = 'Active (6-7 days/week)';
                            case ActivityLevel.veryActive:
                              label = 'Very Active (Phys job/training)';
                          }
                          return DropdownMenuItem(value: a, child: Text(label));
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _activityLevel = v);
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<GoalType>(
                        value: _goal,
                        decoration: const InputDecoration(labelText: 'Goal'),
                        items: GoalType.values.map((g) {
                          return DropdownMenuItem(
                            value: g,
                            child: Text(g.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _goal = v);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _calorieTargetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Override Calorie Target (Optional)',
                          helperText: 'Leave blank to auto-calculate',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('SAVE PROFILE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
