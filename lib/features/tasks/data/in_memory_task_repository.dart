import '../domain/app_settings.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'seed_tasks.dart';

/// In-memory repository used in widget/unit tests and isolated previews.
class InMemoryTaskRepository implements TaskRepository {
  List<Task> _tasks;
  List<CustomCategory> _customCategories;
  AppSettings _settings;

  InMemoryTaskRepository({
    List<Task>? initialTasks,
    List<CustomCategory>? initialCustomCategories,
    bool initialDarkMode = false,
    AppSettings? initialSettings,
  }) : _tasks = List<Task>.from(initialTasks ?? buildDefaultSeedTasks()),
       _customCategories = List<CustomCategory>.from(
         initialCustomCategories ?? const [],
       ),
       _settings = (initialSettings ?? const AppSettings()).copyWith(
         isDarkMode: initialSettings?.isDarkMode ?? initialDarkMode,
       );

  @override
  Future<TaskStorageState> loadState() async {
    return TaskStorageState(
      tasks: List<Task>.from(_tasks),
      customCategories: List<CustomCategory>.from(_customCategories),
      isDarkMode: _settings.isDarkMode,
      settings: _settings,
    );
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    _tasks = List<Task>.from(tasks);
  }

  @override
  Future<void> saveCustomCategories(List<CustomCategory> categories) async {
    _customCategories = List<CustomCategory>.from(categories);
  }

  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    _settings = _settings.copyWith(isDarkMode: isDarkMode);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
