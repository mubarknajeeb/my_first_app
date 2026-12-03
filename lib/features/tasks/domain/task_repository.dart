import 'app_settings.dart';
import 'task.dart';

/// Snapshot of persisted application state loaded at startup.
class TaskStorageState {
  final List<Task> tasks;
  final List<CustomCategory> customCategories;
  final bool isDarkMode;
  final AppSettings settings;

  const TaskStorageState({
    required this.tasks,
    this.customCategories = const [],
    required this.isDarkMode,
    AppSettings? settings,
  }) : settings = settings ?? const AppSettings();
}

/// Abstract persistence boundary keeping storage details out of domain/UI layers.
abstract class TaskRepository {
  Future<TaskStorageState> loadState();
  Future<void> saveTasks(List<Task> tasks);
  Future<void> saveCustomCategories(List<CustomCategory> categories);
  Future<void> saveDarkMode(bool isDarkMode);
  Future<void> saveSettings(AppSettings settings);
}
