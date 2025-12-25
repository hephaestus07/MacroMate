import 'package:hive_flutter/hive_flutter.dart';
import 'package:macromate/data/models/user_profile.dart';

class ProfileStorageService {
  static const String _boxName = 'profile';
  static const String _profileKey = 'profile';
  Box? _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  Future<UserProfile?> loadProfile() async {
    if (_box == null) {
      await init();
    }

    final data = _box!.get(_profileKey);
    if (data == null) {
      return null;
    }

    try {
      if (data is Map) {
        // Safe casting from dynamic Map to Map<String, dynamic>
        final map = Map<String, dynamic>.from(data);
        return UserProfile.fromMap(map);
      }
    } catch (e) {
      // In case of error (e.g. data corruption), return null so user can recreate
      // Error loading profile, return null

      return null;
    }
    return null;
  }

  Future<void> saveProfile(UserProfile profile) async {
    if (_box == null) {
      await init();
    }
    await _box!.put(_profileKey, profile.toMap());
  }
}
