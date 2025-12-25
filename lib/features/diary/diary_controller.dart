import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macromate/data/models/diary_entry.dart';
import 'package:macromate/data/services/diary_storage_service.dart';

class DiaryController extends StateNotifier<List<DiaryEntry>> {
  final DiaryStorageService _storage = DiaryStorageService();
  bool _initialized = false;

  DiaryController() : super([]) {
    _initialize();
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    try {
      await _storage.init();
      final entries = await _storage.loadEntries();
      state = entries;
      _initialized = true;
    } catch (e) {
      // If storage fails, start with empty list
      state = [];
      _initialized = true;
    }
  }

  Future<void> _save() async {
    if (!_initialized) {
      await _initialize();
    }
    try {
      await _storage.saveEntries(state);
    } catch (e) {
      // Silently fail - entries are still in memory
    }
  }

  void addEntry(DiaryEntry entry) {
    state = [...state, entry];
    _save();
  }

  void removeEntry(DiaryEntry entry) {
    state = state.where((e) => e != entry).toList();
    _save();
  }

  void clearDay(DateTime day) {
    final targetDate = DateTime(day.year, day.month, day.day);
    state = state.where((entry) {
      final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
      // Keep entries that are NOT on the target day
      return entryDate.year != targetDate.year ||
          entryDate.month != targetDate.month ||
          entryDate.day != targetDate.day;
    }).toList();
    _save();
  }
}

final diaryProvider = StateNotifierProvider<DiaryController, List<DiaryEntry>>(
  (ref) => DiaryController(),
);

