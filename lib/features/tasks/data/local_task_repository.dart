import 'dart:convert';

import '../domain/app_settings.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'seed_tasks.dart';
import 'storage_backend.dart';

/// Cross-platform persistent repository storing tasks, custom categories, and settings as JSON.
class LocalTaskRepository implements TaskRepository {
  static const String tasksKey = 'tasks_v1';
  static const String customCategoriesKey = 'custom_categories_v1';
  static const String darkModeKey = 'is_dark_mode_v1';
  static const String settingsKey = 'app_settings_v1';

  final StorageBackend _backend;

  LocalTaskRepository({StorageBackend? backend})
      : _backend = backend ?? createPlatformStorageBackend();

  @override
  Future<TaskStorageState> loadState() async {
    final rawDark = await _backend.read(darkModeKey);
    final legacyDarkMode = rawDark == 'true';
    final settings = _decodeSettings(
      await _backend.read(settingsKey),
      legacyDarkMode: legacyDarkMode,
    );
    final customCategories = _decodeCustomCategories(
      await _backend.read(customCategoriesKey),
    );

    final rawTasks = await _backend.read(tasksKey);
    if (rawTasks == null) {
      final seeded = buildDefaultSeedTasks();
      await saveTasks(seeded);
      return TaskStorageState(
        tasks: seeded,
        customCategories: customCategories,
        isDarkMode: settings.isDarkMode,
        settings: settings,
      );
    }

    try {
      final decoded = jsonDecode(rawTasks);
      if (decoded is! List) {
        return TaskStorageState(
          tasks: const [],
          customCategories: customCategories,
          isDarkMode: settings.isDarkMode,
          settings: settings,
        );
      }
      final tasks = decoded
          .whereType<Map>()
          .map((item) => Task.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      return TaskStorageState(
        tasks: tasks,
        customCategories: customCategories,
        isDarkMode: settings.isDarkMode,
        settings: settings,
      );
    } catch (_) {
      // Recover safely from corrupted JSON without blocking startup.
      return TaskStorageState(
        tasks: const [],
        customCategories: customCategories,
        isDarkMode: settings.isDarkMode,
        settings: settings,
      );
    }
  }

  AppSettings _decodeSettings(String? raw, {required bool legacyDarkMode}) {
    if (raw == null || raw.trim().isEmpty) {
      return AppSettings(isDarkMode: legacyDarkMode);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return AppSettings(isDarkMode: legacyDarkMode);
      }
      final parsed = AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      // Honor explicit legacy dark mode flag if settings lacked isDarkMode.
      if (!decoded.containsKey('isDarkMode')) {
        return parsed.copyWith(isDarkMode: legacyDarkMode);
      }
      return parsed;
    } catch (_) {
      return AppSettings(isDarkMode: legacyDarkMode);
    }
  }

  List<CustomCategory> _decodeCustomCategories(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => CustomCategory.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await _backend.write(tasksKey, encoded);
  }

  @override
  Future<void> saveCustomCategories(List<CustomCategory> categories) async {
    final encoded =
        jsonEncode(categories.map((cat) => cat.toJson()).toList());
    await _backend.write(customCategoriesKey, encoded);
  }

  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    await _backend.write(darkModeKey, isDarkMode ? 'true' : 'false');
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _backend.write(settingsKey, jsonEncode(settings.toJson()));
    await saveDarkMode(settings.isDarkMode);
  }
}
