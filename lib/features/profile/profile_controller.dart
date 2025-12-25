import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macromate/data/models/user_profile.dart';
import 'package:macromate/data/services/profile_storage_service.dart';

class ProfileController extends StateNotifier<UserProfile?> {
  final ProfileStorageService _storage = ProfileStorageService();

  ProfileController() : super(null) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _storage.loadProfile();
    state = profile;
  }

  Future<void> updateProfile(UserProfile profile) async {
    // Optimistic update
    state = profile;
    // Persist
    await _storage.saveProfile(profile);
  }

  Future<void> clearProfile() async {
    // This might be useful later, though not strictly required by this step
    // state = null;
    // await _storage.clear();
  }
}

final profileProvider = StateNotifierProvider<ProfileController, UserProfile?>(
  (ref) => ProfileController(),
);
