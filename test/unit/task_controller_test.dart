import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/features/tasks/data/in_memory_task_repository.dart';
import 'package:my_first_app/features/tasks/data/local_task_repository.dart';
import 'package:my_first_app/features/tasks/data/storage_backend.dart';
import 'package:my_first_app/features/tasks/domain/app_settings.dart';
import 'package:my_first_app/features/tasks/domain/task.dart';
import 'package:my_first_app/features/tasks/domain/task_enums.dart';
import 'package:my_first_app/features/tasks/presentation/state/task_controller.dart';

class _FakeStorageBackend implements StorageBackend {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  group('v2 Task model serialization & helpers', () {
    test('toJson and fromJson round-trip preserves v2 fields', () {
      final created = DateTime(2026, 12, 1, 10, 30);
      final due = DateTime(2026, 12, 5, 14, 15);
      final task = Task(
        id: 't-100',
        title: 'إعداد العرض التقديمي',
        note: 'مراجعة الشرائح الأخيرة',
        isDone: true,
        category: TaskCategory.work,
        customCategoryId: 'cat-1',
        priority: TaskPriority.high,
        createdAt: created,
        dueDate: due,
        subtasks: const [
          SubTask(id: 's1', title: 'جمع البيانات', isDone: true),
          SubTask(id: 's2', title: 'تصميم الشرائح', isDone: false),
        ],
        recurrence: RecurrenceType.weekly,
        isPinned: true,
        hasReminder: true,
      );

      final decoded = Task.fromJson(task.toJson());
      expect(decoded.id, 't-100');
      expect(decoded.title, 'إعداد العرض التقديمي');
      expect(decoded.note, 'مراجعة الشرائح الأخيرة');
      expect(decoded.isDone, isTrue);
      expect(decoded.category, TaskCategory.work);
      expect(decoded.customCategoryId, 'cat-1');
      expect(decoded.priority, TaskPriority.high);
      expect(decoded.createdAt, created);
      expect(decoded.dueDate, due);
      expect(decoded.subtasks.length, 2);
      expect(decoded.completedSubtasksCount, 1);
      expect(decoded.recurrence, RecurrenceType.weekly);
      expect(decoded.isPinned, isTrue);
      expect(decoded.hasReminder, isTrue);
    });

    test('fromJson falls back safely on unknown enums and missing values', () {
      final decoded = Task.fromJson({
        'id': '',
        'title': '',
        'category': 'unknown_cat',
        'priority': 'unknown_prio',
        'recurrence': 'hourly',
        'createdAt': 'not-a-date',
      });

      expect(decoded.id, isNotEmpty);
      expect(decoded.title, 'مهمة بدون عنوان');
      expect(decoded.category, TaskCategory.personal);
      expect(decoded.priority, TaskPriority.medium);
      expect(decoded.recurrence, RecurrenceType.none);
      expect(decoded.subtasks, isEmpty);
      expect(decoded.dueDate, isNull);
    });

    test('RecurrenceType.nextDateFrom advances daily, weekly, and monthly', () {
      final base = DateTime(2026, 1, 31, 9, 30);
      expect(
        RecurrenceType.daily.nextDateFrom(base),
        DateTime(2026, 2, 1, 9, 30),
      );
      expect(
        RecurrenceType.weekly.nextDateFrom(base),
        DateTime(2026, 2, 7, 9, 30),
      );
      expect(
        RecurrenceType.monthly.nextDateFrom(base),
        DateTime(2026, 2, 28, 9, 30),
      );
    });
  });

  group('LocalTaskRepository persistence', () {
    test('seeds once and persists tasks, custom categories, and dark mode',
        () async {
      final backend = _FakeStorageBackend();
      final repo = LocalTaskRepository(backend: backend);

      final firstLoad = await repo.loadState();
      expect(firstLoad.tasks.length, 3);
      expect(firstLoad.customCategories, isEmpty);
      expect(firstLoad.isDarkMode, isFalse);

      await repo.saveTasks([]);
      await repo.saveCustomCategories(const [
        CustomCategory(
          id: 'c1',
          name: 'صحة',
          icon: '❤️',
          colorValue: 0xFFD63031,
        ),
      ]);
      await repo.saveDarkMode(true);

      final secondRepo = LocalTaskRepository(backend: backend);
      final secondLoad = await secondRepo.loadState();
      expect(secondLoad.tasks, isEmpty);
      expect(secondLoad.customCategories.length, 1);
      expect(secondLoad.customCategories.first.name, 'صحة');
      expect(secondLoad.isDarkMode, isTrue);
    });

    test('recovers cleanly from corrupted JSON', () async {
      final backend = _FakeStorageBackend();
      backend.values[LocalTaskRepository.tasksKey] = '{bad-json';
      final repo = LocalTaskRepository(backend: backend);

      final state = await repo.loadState();
      expect(state.tasks, isEmpty);
    });
  });

  group('v2 TaskController features', () {
    test('pinned tasks stay first, subtasks toggle, and recurring task spawns next',
        () async {
      final now = DateTime(2026, 12, 3, 10, 0);
      final tasks = [
        Task(
          id: 'a',
          title: 'مهمة عادية',
          category: TaskCategory.work,
          priority: TaskPriority.high,
          createdAt: now,
        ),
        Task(
          id: 'b',
          title: 'مراجعة يومية',
          category: TaskCategory.study,
          priority: TaskPriority.low,
          createdAt: now.subtract(const Duration(hours: 2)),
          dueDate: DateTime(2026, 12, 3, 8, 0),
          recurrence: RecurrenceType.daily,
          isPinned: true,
          subtasks: const [
            SubTask(id: 's1', title: 'قراءة', isDone: false),
          ],
        ),
      ];

      final controller = TaskController(
        repository: InMemoryTaskRepository(initialTasks: tasks),
      );
      await controller.initialize();

      // Pinned 'b' stays ahead of unpinned 'a' even when sorting by priority
      controller.setSortType(SortType.priorityHighFirst);
      expect(controller.filteredTasks.first.id, 'b');

      // Subtask toggle updates completion
      controller.toggleSubtask('b', 's1');
      final bTask = controller.tasks.firstWhere((t) => t.id == 'b');
      expect(bTask.completedSubtasksCount, 1);

      // Completing recurring task 'b' spawns next day occurrence with reset subtasks
      final next = controller.toggleTask('b');
      expect(next, isNotNull);
      expect(next!.isDone, isFalse);
      expect(next.dueDate, DateTime(2026, 12, 4, 8, 0));
      expect(next.subtasks.first.isDone, isFalse);
      expect(controller.totalCount, 3);
    });

    test('exportBackupJson and importBackupJson round-trip and custom categories',
        () async {
      final controller1 = TaskController(
        repository: InMemoryTaskRepository(initialTasks: const []),
      );
      await controller1.initialize();
      controller1.addCustomCategory(const CustomCategory(
        id: 'cat-custom',
        name: 'تسوق',
        icon: '🛒',
        colorValue: 0xFF00B894,
      ));
      controller1.addTask(Task(
        id: 't1',
        title: 'شراء مستلزمات',
        category: TaskCategory.personal,
        customCategoryId: 'cat-custom',
        priority: TaskPriority.medium,
        createdAt: DateTime(2026, 12, 3),
      ));

      final backup = controller1.exportBackupJson();

      final controller2 = TaskController(
        repository: InMemoryTaskRepository(initialTasks: const []),
      );
      await controller2.initialize();

      final badResult = controller2.importBackupJson('invalid');
      expect(badResult.ok, isFalse);

      final result = controller2.importBackupJson(backup, replaceExisting: true);
      expect(result.ok, isTrue);
      expect(result.importedCount, 1);
      expect(controller2.customCategories.length, 1);
      expect(controller2.tasks.first.title, 'شراء مستلزمات');

      controller2.deleteCustomCategory('cat-custom');
      expect(controller2.customCategories, isEmpty);
      expect(controller2.tasks.first.customCategoryId, isNull);
    });
  });

  group('v2.1 AppSettings, focus tracking, duplicate, and summary', () {
    test('AppSettings serializes and falls back safely on invalid values', () {
      const original = AppSettings(
        isDarkMode: true,
        accentColorValue: 0xFF0984E3,
        compactMode: true,
        confirmDelete: true,
        showCompletedTasks: false,
        defaultSortType: SortType.priorityHighFirst,
        defaultFocusMinutes: 45,
        completedFocusSessions: 4,
        totalFocusMinutes: 120,
      );

      final roundTrip = AppSettings.fromJson(original.toJson());
      expect(roundTrip.isDarkMode, isTrue);
      expect(roundTrip.accentColorValue, 0xFF0984E3);
      expect(roundTrip.compactMode, isTrue);
      expect(roundTrip.confirmDelete, isTrue);
      expect(roundTrip.showCompletedTasks, isFalse);
      expect(roundTrip.defaultSortType, SortType.priorityHighFirst);
      expect(roundTrip.defaultFocusMinutes, 45);
      expect(roundTrip.completedFocusSessions, 4);
      expect(roundTrip.totalFocusMinutes, 120);

      final fallback = AppSettings.fromJson({
        'defaultSortType': 'unknown',
        'defaultFocusMinutes': 999,
        'completedFocusSessions': -5,
      });
      expect(fallback.defaultSortType, SortType.newest);
      expect(fallback.defaultFocusMinutes, AppSettings.maxFocusMinutes);
      expect(fallback.completedFocusSessions, 0);
    });

    test('LocalTaskRepository persists AppSettings and migrates legacy dark flag',
        () async {
      final backend = _FakeStorageBackend();
      backend.values[LocalTaskRepository.darkModeKey] = 'true';
      final repo1 = LocalTaskRepository(backend: backend);

      final migrated = await repo1.loadState();
      expect(migrated.isDarkMode, isTrue);
      expect(migrated.settings.isDarkMode, isTrue);

      await repo1.saveSettings(
        migrated.settings.copyWith(
          accentColorValue: 0xFF00B894,
          compactMode: true,
          defaultFocusMinutes: 15,
          completedFocusSessions: 2,
          totalFocusMinutes: 50,
        ),
      );

      final repo2 = LocalTaskRepository(backend: backend);
      final reloaded = await repo2.loadState();
      expect(reloaded.settings.accentColorValue, 0xFF00B894);
      expect(reloaded.settings.compactMode, isTrue);
      expect(reloaded.settings.defaultFocusMinutes, 15);
      expect(reloaded.settings.completedFocusSessions, 2);
      expect(reloaded.settings.totalFocusMinutes, 50);
    });

    test('duplicateTask, showCompletedTasks filter, focus tracking & summary',
        () async {
      final controller = TaskController(
        repository: InMemoryTaskRepository(),
      );
      await controller.initialize();

      // Default seed has 1 completed and 2 incomplete
      expect(controller.filteredTasks.length, 3);
      controller.setShowCompletedTasks(false);
      expect(controller.filteredTasks.length, 2);
      controller.setStatusFilter(FilterType.completed);
      expect(controller.filteredTasks.length, 1);
      controller.setStatusFilter(FilterType.all);
      controller.setShowCompletedTasks(true);

      final copy = controller.duplicateTask('1');
      expect(copy, isNotNull);
      expect(copy!.title, contains('(نسخة)'));
      expect(copy.isDone, isFalse);
      expect(controller.totalCount, 4);

      controller.recordFocusSession(25);
      expect(controller.completedFocusSessions, 1);
      expect(controller.totalFocusMinutes, 25);

      final summary = controller.exportReadableSummary();
      expect(summary, contains('ملخص مهامي'));
      expect(summary, contains('جلسات التركيز: 1'));

      controller.clearAllTasks();
      expect(controller.totalCount, 0);
      controller.resetToSeedTasks();
      expect(controller.totalCount, 3);
    });
  });
}
