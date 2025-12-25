import 'package:hive_flutter/hive_flutter.dart';
import 'package:macromate/data/models/diary_entry.dart';

class DiaryStorageService {
  static const String _boxName = 'diary';
  static const String _entriesKey = 'entries';
  Box? _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  Future<List<DiaryEntry>> loadEntries() async {
    if (_box == null) {
      await init();
    }

    final entriesData = _box!.get(_entriesKey);
    if (entriesData == null) {
      return [];
    }

    if (entriesData is List) {
      try {
        return entriesData
            .map((item) {
              // Safely convert Hive's Map<dynamic, dynamic> to Map<String, dynamic>
              final map = item is Map
                  ? Map<String, dynamic>.from(item)
                  : <String, dynamic>{};
              return DiaryEntry.fromMap(map);
            })
            .toList();
      } catch (e) {
        // If deserialization fails, return empty list
        return [];
      }
    }

    return [];
  }

  Future<void> saveEntries(List<DiaryEntry> entries) async {
    if (_box == null) {
      await init();
    }

    final entriesData = entries.map((entry) => entry.toMap()).toList();
    await _box!.put(_entriesKey, entriesData);
  }
}

