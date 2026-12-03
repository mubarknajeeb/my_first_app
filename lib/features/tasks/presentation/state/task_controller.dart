import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/notification_service.dart';
import '../../data/seed_tasks.dart';
import '../../domain/app_settings.dart';
import '../../domain/task.dart';
import '../../domain/task_enums.dart';
import '../../domain/task_repository.dart';

/// Central state controller managing tasks, subtasks, recurrence, categories, settings, and persistence.
class TaskController extends ChangeNotifier {
  final TaskRepository _repository;
  final TaskNotificationScheduler _scheduler;

  List<Task> _tasks = [];
  List<CustomCategory> _customCategories = [];
  AppSettings _settings = const AppSettings();
  bool _isInitialized = false;

  FilterType _statusFilter = FilterType.all;
  TaskCategory? _categoryFilter;
  String? _customCategoryFilter;
  TaskPriority? _priorityFilter;
  bool _todayOnlyFilter = false;
  SortType _sortType = SortType.newest;
  String _searchQuery = '';

  TaskController({
    required this._repository,
    this._scheduler = const NoopNotificationScheduler(),
  });

  List<Task> get tasks => List<Task>.unmodifiable(_tasks);
  List<CustomCategory> get customCategories =>
      List<CustomCategory>.unmodifiable(_customCategories);
  AppSettings get settings => _settings;
  bool get isDarkMode => _settings.isDarkMode;
  int get accentColorValue => _settings.accentColorValue;
  bool get compactMode => _settings.compactMode;
  bool get confirmDelete => _settings.confirmDelete;
  bool get showCompletedTasks => _settings.showCompletedTasks;
  int get defaultFocusMinutes => _settings.defaultFocusMinutes;
  int get completedFocusSessions => _settings.completedFocusSessions;
  int get totalFocusMinutes => _settings.totalFocusMinutes;
  bool get isInitialized => _isInitialized;
  FilterType get statusFilter => _statusFilter;
  TaskCategory? get categoryFilter => _categoryFilter;
  String? get customCategoryFilter => _customCategoryFilter;
  TaskPriority? get priorityFilter => _priorityFilter;
  bool get todayOnlyFilter => _todayOnlyFilter;
  SortType get sortType => _sortType;
  String get searchQuery => _searchQuery;

  bool get hasActiveFilters =>
      _statusFilter != FilterType.all ||
      _categoryFilter != null ||
      _customCategoryFilter != null ||
      _priorityFilter != null ||
      _todayOnlyFilter ||
      _searchQuery.trim().isNotEmpty;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isDone).length;
  int get inProgressCount => _tasks.where((t) => !t.isDone).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue()).length;
  int get todayCount =>
      _tasks.where((t) => !t.isDone && (t.isDueToday() || t.isOverdue())).length;

  double get progress => _tasks.isEmpty ? 0 : completedCount / _tasks.length;

  CustomCategory? findCustomCategory(String? id) {
    if (id == null) return null;
    for (final cat in _customCategories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  int countByCategory(TaskCategory category) =>
      _tasks
          .where((t) => t.customCategoryId == null && t.category == category)
          .length;

  int completedByCategory(TaskCategory category) =>
      _tasks
          .where((t) =>
              t.customCategoryId == null && t.category == category && t.isDone)
          .length;

  int countByCustomCategory(String categoryId) =>
      _tasks.where((t) => t.customCategoryId == categoryId).length;

  int completedByCustomCategory(String categoryId) =>
      _tasks.where((t) => t.customCategoryId == categoryId && t.isDone).length;

  int countByPriority(TaskPriority priority) =>
      _tasks.where((t) => t.priority == priority).length;

  int pendingByPriority(TaskPriority priority) =>
      _tasks.where((t) => t.priority == priority && !t.isDone).length;

  List<Task> get filteredTasks {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _tasks.where((task) {
      final matchesSearch = query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          task.note.toLowerCase().contains(query) ||
          task.subtasks.any((s) => s.title.toLowerCase().contains(query));

      final matchesStatus = switch (_statusFilter) {
        FilterType.all => _settings.showCompletedTasks || !task.isDone,
        FilterType.inProgress => !task.isDone,
        FilterType.completed => task.isDone,
      };

      final matchesCategory = _customCategoryFilter != null
          ? task.customCategoryId == _customCategoryFilter
          : (_categoryFilter == null ||
              (task.customCategoryId == null &&
                  task.category == _categoryFilter));

      final matchesPriority =
          _priorityFilter == null || task.priority == _priorityFilter;

      final matchesToday =
          !_todayOnlyFilter || task.isDueToday() || task.isOverdue();

      return matchesSearch &&
          matchesStatus &&
          matchesCategory &&
          matchesPriority &&
          matchesToday;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (_sortType) {
        case SortType.newest:
          return b.createdAt.compareTo(a.createdAt);
        case SortType.priorityHighFirst:
          final weightCmp = b.priority.weight.compareTo(a.priority.weight);
          if (weightCmp != 0) return weightCmp;
          return b.createdAt.compareTo(a.createdAt);
        case SortType.dueDateSoonest:
          if (a.dueDate != null && b.dueDate != null) {
            final dueCmp = a.dueDate!.compareTo(b.dueDate!);
            if (dueCmp != 0) return dueCmp;
            return b.priority.weight.compareTo(a.priority.weight);
          }
          if (a.dueDate != null) return -1;
          if (b.dueDate != null) return 1;
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return filtered;
  }

  Future<void> initialize() async {
    final state = await _repository.loadState();
    _tasks = List<Task>.from(state.tasks);
    _customCategories = List<CustomCategory>.from(state.customCategories);
    _settings = state.settings.copyWith(isDarkMode: state.isDarkMode);
    _sortType = _settings.defaultSortType;
    _isInitialized = true;
    notifyListeners();
  }

  void _updateSettings(AppSettings next) {
    _settings = next;
    notifyListeners();
    _repository.saveSettings(_settings);
  }

  void toggleTheme() {
    _updateSettings(_settings.copyWith(isDarkMode: !_settings.isDarkMode));
  }

  void setAccentColor(int colorValue) {
    if (_settings.accentColorValue == colorValue) return;
    _updateSettings(_settings.copyWith(accentColorValue: colorValue));
  }

  void setCompactMode(bool value) {
    if (_settings.compactMode == value) return;
    _updateSettings(_settings.copyWith(compactMode: value));
  }

  void setConfirmDelete(bool value) {
    if (_settings.confirmDelete == value) return;
    _updateSettings(_settings.copyWith(confirmDelete: value));
  }

  void setShowCompletedTasks(bool value) {
    if (_settings.showCompletedTasks == value) return;
    _updateSettings(_settings.copyWith(showCompletedTasks: value));
  }

  void setDefaultSortType(SortType sort) {
    _sortType = sort;
    _updateSettings(_settings.copyWith(defaultSortType: sort));
  }

  void setDefaultFocusMinutes(int minutes) {
    final clamped = minutes.clamp(
      AppSettings.minFocusMinutes,
      AppSettings.maxFocusMinutes,
    );
    if (_settings.defaultFocusMinutes == clamped) return;
    _updateSettings(_settings.copyWith(defaultFocusMinutes: clamped));
  }

  void recordFocusSession(int minutes) {
    final safeMinutes = minutes < 1 ? 1 : minutes;
    _updateSettings(
      _settings.copyWith(
        completedFocusSessions: _settings.completedFocusSessions + 1,
        totalFocusMinutes: _settings.totalFocusMinutes + safeMinutes,
      ),
    );
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(FilterType filter) {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    notifyListeners();
  }

  void setCategoryFilter(TaskCategory? category) {
    _categoryFilter = category;
    _customCategoryFilter = null;
    notifyListeners();
  }

  void setCustomCategoryFilter(String? categoryId) {
    _customCategoryFilter = categoryId;
    if (categoryId != null) {
      _categoryFilter = null;
    }
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    if (_priorityFilter == priority) return;
    _priorityFilter = priority;
    notifyListeners();
  }

  void toggleTodayOnlyFilter() {
    _todayOnlyFilter = !_todayOnlyFilter;
    notifyListeners();
  }

  void setSortType(SortType sort) {
    if (_sortType == sort) return;
    _sortType = sort;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = FilterType.all;
    _categoryFilter = null;
    _customCategoryFilter = null;
    _priorityFilter = null;
    _todayOnlyFilter = false;
    _searchQuery = '';
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.insert(0, task);
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.syncTaskReminder(task);
  }

  /// Duplicates an existing task as a fresh incomplete task at the top of the list.
  Task? duplicateTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;
    final source = _tasks[idx];
    final now = DateTime.now();
    final copy = Task(
      id: '${now.microsecondsSinceEpoch}_dup',
      title: '${source.title} (نسخة)',
      note: source.note,
      isDone: false,
      category: source.category,
      customCategoryId: source.customCategoryId,
      priority: source.priority,
      createdAt: now,
      dueDate: source.dueDate,
      subtasks: source.subtasks
          .asMap()
          .entries
          .map(
            (e) => SubTask(
              id: 'sub_${now.microsecondsSinceEpoch}_${e.key}',
              title: e.value.title,
              isDone: false,
            ),
          )
          .toList(),
      recurrence: source.recurrence,
      isPinned: false,
      hasReminder: source.hasReminder,
    );
    _tasks.insert(0, copy);
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.syncTaskReminder(copy);
    return copy;
  }

  /// Moves a task's due date to tomorrow while keeping its reminder time if set.
  void rescheduleTaskTomorrow(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final current = _tasks[idx];
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    final prevDue = current.dueDate;
    final nextDue = DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      prevDue?.hour ?? 0,
      prevDue?.minute ?? 0,
    );
    final updated = current.copyWith(dueDate: nextDue);
    _tasks[idx] = updated;
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.syncTaskReminder(updated);
  }

  void updateTask(Task updated) {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.syncTaskReminder(updated);
  }

  void togglePin(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(isPinned: !_tasks[idx].isPinned);
    notifyListeners();
    _repository.saveTasks(_tasks);
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    final updatedSubtasks = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(isDone: !s.isDone) : s)
        .toList();
    _tasks[idx] = task.copyWith(subtasks: updatedSubtasks);
    notifyListeners();
    _repository.saveTasks(_tasks);
  }

  /// Toggles task completion and spawns the next occurrence when completing a recurring task.
  Task? toggleTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;

    final current = _tasks[idx];
    final nextDone = !current.isDone;
    final updated = current.copyWith(isDone: nextDone);
    _tasks[idx] = updated;
    _scheduler.syncTaskReminder(updated);

    Task? nextOccurrence;
    if (nextDone && current.recurrence != RecurrenceType.none) {
      final baseDate = current.dueDate ?? DateTime.now();
      final nextDue = current.recurrence.nextDateFrom(baseDate);
      final resetSubtasks =
          current.subtasks.map((s) => s.copyWith(isDone: false)).toList();

      nextOccurrence = Task(
        id: '${DateTime.now().microsecondsSinceEpoch}_r',
        title: current.title,
        note: current.note,
        isDone: false,
        category: current.category,
        customCategoryId: current.customCategoryId,
        priority: current.priority,
        createdAt: DateTime.now(),
        dueDate: nextDue,
        subtasks: resetSubtasks,
        recurrence: current.recurrence,
        isPinned: current.isPinned,
        hasReminder: current.hasReminder,
      );
      _tasks.insert(0, nextOccurrence);
      _scheduler.syncTaskReminder(nextOccurrence);
    }

    notifyListeners();
    _repository.saveTasks(_tasks);
    return nextOccurrence;
  }

  ({Task task, int index})? deleteTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;
    final removed = _tasks.removeAt(idx);
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.cancelTaskReminder(removed.id);
    return (task: removed, index: idx);
  }

  void restoreTask(Task task, {int? index}) {
    if (_tasks.any((t) => t.id == task.id)) return;
    final insertAt = (index != null && index >= 0 && index <= _tasks.length)
        ? index
        : 0;
    _tasks.insert(insertAt, task);
    notifyListeners();
    _repository.saveTasks(_tasks);
    _scheduler.syncTaskReminder(task);
  }

  List<Task> clearCompleted() {
    final completed = _tasks.where((t) => t.isDone).toList();
    if (completed.isEmpty) return const [];
    _tasks.removeWhere((t) => t.isDone);
    notifyListeners();
    _repository.saveTasks(_tasks);
    return completed;
  }

  void restoreMany(List<Task> tasksToRestore) {
    for (final task in tasksToRestore.reversed) {
      if (!_tasks.any((t) => t.id == task.id)) {
        _tasks.insert(0, task);
        _scheduler.syncTaskReminder(task);
      }
    }
    notifyListeners();
    _repository.saveTasks(_tasks);
  }

  /// Replaces current tasks with the default starter tasks.
  void resetToSeedTasks() {
    for (final existing in _tasks) {
      _scheduler.cancelTaskReminder(existing.id);
    }
    _tasks = buildDefaultSeedTasks();
    for (final task in _tasks) {
      _scheduler.syncTaskReminder(task);
    }
    notifyListeners();
    _repository.saveTasks(_tasks);
  }

  /// Removes all tasks and cancels scheduled reminders.
  void clearAllTasks() {
    for (final existing in _tasks) {
      _scheduler.cancelTaskReminder(existing.id);
    }
    _tasks = [];
    notifyListeners();
    _repository.saveTasks(_tasks);
  }

  /// Formats a human-readable Arabic task & progress summary for sharing.
  String exportReadableSummary() {
    final pct = (progress * 100).toInt();
    final buf = StringBuffer()
      ..writeln('📋 ملخص مهامي — مدير المهام')
      ..writeln(
        'الإنجاز: $completedCount / $totalCount ($pct%) | قيد الإنجاز: $inProgressCount | متأخرة: $overdueCount',
      )
      ..writeln(
        '⏱️ جلسات التركيز: $completedFocusSessions ($totalFocusMinutes دقيقة)',
      )
      ..writeln('');

    if (_tasks.isEmpty) {
      buf.writeln('لا توجد مهام حالياً.');
      return buf.toString().trim();
    }

    final pending = _tasks.where((t) => !t.isDone).toList();
    final completed = _tasks.where((t) => t.isDone).toList();

    if (pending.isNotEmpty) {
      buf.writeln('⏳ قيد الإنجاز (${pending.length}):');
      for (final t in pending) {
        final pin = t.isPinned ? '📌 ' : '';
        buf.writeln('• $pin${t.title} [${t.priority.label}]');
      }
      buf.writeln('');
    }
    if (completed.isNotEmpty) {
      buf.writeln('✅ المكتملة (${completed.length}):');
      for (final t in completed) {
        buf.writeln('• ${t.title}');
      }
    }
    return buf.toString().trim();
  }

  void addCustomCategory(CustomCategory category) {
    _customCategories.add(category);
    notifyListeners();
    _repository.saveCustomCategories(_customCategories);
  }

  void deleteCustomCategory(String categoryId) {
    _customCategories.removeWhere((c) => c.id == categoryId);
    if (_customCategoryFilter == categoryId) {
      _customCategoryFilter = null;
    }
    _tasks = _tasks
        .map((t) => t.customCategoryId == categoryId
            ? t.copyWith(clearCustomCategoryId: true)
            : t)
        .toList();
    notifyListeners();
    _repository.saveCustomCategories(_customCategories);
    _repository.saveTasks(_tasks);
  }

  /// Exports tasks, custom categories, and settings as formatted JSON.
  String exportBackupJson() {
    final payload = {
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'isDarkMode': _settings.isDarkMode,
      'settings': _settings.toJson(),
      'customCategories': _customCategories.map((c) => c.toJson()).toList(),
      'tasks': _tasks.map((t) => t.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Imports tasks and custom categories from a backup JSON string.
  ({bool ok, String message, int importedCount}) importBackupJson(
    String rawJson, {
    bool replaceExisting = false,
  }) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return (
          ok: false,
          message: 'صيغة JSON غير صالحة للاستيراد',
          importedCount: 0,
        );
      }

      final rawTasks = decoded['tasks'];
      if (rawTasks is! List) {
        return (
          ok: false,
          message: 'الملف لا يحتوي على قائمة مهام صالحة',
          importedCount: 0,
        );
      }

      final importedTasks = rawTasks
          .whereType<Map>()
          .map((m) => Task.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      final rawCategories = decoded['customCategories'];
      final importedCategories = rawCategories is List
          ? rawCategories
              .whereType<Map>()
              .map((m) => CustomCategory.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const <CustomCategory>[];

      if (replaceExisting) {
        for (final existing in _tasks) {
          _scheduler.cancelTaskReminder(existing.id);
        }
        _tasks = importedTasks;
        _customCategories = List<CustomCategory>.from(importedCategories);
      } else {
        final existingCategoryIds = _customCategories.map((c) => c.id).toSet();
        for (final cat in importedCategories) {
          if (existingCategoryIds.add(cat.id)) {
            _customCategories.add(cat);
          }
        }
        final existingTaskIds = _tasks.map((t) => t.id).toSet();
        for (final task in importedTasks.reversed) {
          if (existingTaskIds.add(task.id)) {
            _tasks.insert(0, task);
          }
        }
      }

      if (replaceExisting) {
        if (decoded['settings'] is Map) {
          _settings = AppSettings.fromJson(
            Map<String, dynamic>.from(decoded['settings'] as Map),
          );
          _sortType = _settings.defaultSortType;
          _repository.saveSettings(_settings);
        } else if (decoded['isDarkMode'] is bool) {
          _settings = _settings.copyWith(
            isDarkMode: decoded['isDarkMode'] as bool,
          );
          _repository.saveSettings(_settings);
        }
      }

      for (final task in _tasks) {
        _scheduler.syncTaskReminder(task);
      }

      notifyListeners();
      _repository.saveCustomCategories(_customCategories);
      _repository.saveTasks(_tasks);

      return (
        ok: true,
        message: 'تم استيراد ${importedTasks.length} مهمة بنجاح',
        importedCount: importedTasks.length,
      );
    } catch (_) {
      return (
        ok: false,
        message: 'تعذرت قراءة النص، تأكد من صحة تنسيق JSON',
        importedCount: 0,
      );
    }
  }
}
