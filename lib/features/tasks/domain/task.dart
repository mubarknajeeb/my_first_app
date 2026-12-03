import 'task_enums.dart';

/// Immutable sub-step item belonging to a parent [Task].
class SubTask {
  final String id;
  final String title;
  final bool isDone;

  const SubTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  SubTask copyWith({String? title, bool? isDone}) {
    return SubTask(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  factory SubTask.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    final rawTitle = json['title']?.toString().trim();
    return SubTask(
      id: (rawId == null || rawId.isEmpty)
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : rawId,
      title: (rawTitle == null || rawTitle.isEmpty) ? 'خطوة فرعية' : rawTitle,
      isDone: json['isDone'] == true,
    );
  }
}

/// User-defined category with custom emoji icon and ARGB color integer.
class CustomCategory {
  final String id;
  final String name;
  final String icon;
  final int colorValue;

  const CustomCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'colorValue': colorValue,
    };
  }

  factory CustomCategory.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    final rawName = json['name']?.toString().trim();
    final rawIcon = json['icon']?.toString().trim();
    final rawColor = json['colorValue'];
    return CustomCategory(
      id: (rawId == null || rawId.isEmpty)
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : rawId,
      name: (rawName == null || rawName.isEmpty) ? 'مخصص' : rawName,
      icon: (rawIcon == null || rawIcon.isEmpty) ? '🏷️' : rawIcon,
      colorValue: rawColor is int ? rawColor : 0xFF6C5CE7,
    );
  }
}

/// Immutable v2 task model with subtasks, recurrence, pinning, reminders, and custom categories.
class Task {
  final String id;
  final String title;
  final String note;
  final bool isDone;
  final TaskCategory category;
  final String? customCategoryId;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final List<SubTask> subtasks;
  final RecurrenceType recurrence;
  final bool isPinned;
  final bool hasReminder;

  const Task({
    required this.id,
    required this.title,
    this.note = '',
    this.isDone = false,
    required this.category,
    this.customCategoryId,
    required this.priority,
    required this.createdAt,
    this.dueDate,
    this.subtasks = const [],
    this.recurrence = RecurrenceType.none,
    this.isPinned = false,
    this.hasReminder = false,
  });

  int get completedSubtasksCount => subtasks.where((s) => s.isDone).length;

  double get subtasksProgress =>
      subtasks.isEmpty ? 0 : completedSubtasksCount / subtasks.length;

  /// Returns true when the task is incomplete and its due date is before today.
  bool isOverdue([DateTime? referenceNow]) {
    if (isDone || dueDate == null) return false;
    final now = referenceNow ?? DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDay.isBefore(todayStart);
  }

  /// Returns true when the task's due date falls on today's calendar day.
  bool isDueToday([DateTime? referenceNow]) {
    if (dueDate == null) return false;
    final now = referenceNow ?? DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  Task copyWith({
    String? title,
    String? note,
    bool? isDone,
    TaskCategory? category,
    String? customCategoryId,
    bool clearCustomCategoryId = false,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    List<SubTask>? subtasks,
    RecurrenceType? recurrence,
    bool? isPinned,
    bool? hasReminder,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      isDone: isDone ?? this.isDone,
      category: category ?? this.category,
      customCategoryId: clearCustomCategoryId
          ? null
          : (customCategoryId ?? this.customCategoryId),
      priority: priority ?? this.priority,
      createdAt: createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      subtasks: subtasks ?? this.subtasks,
      recurrence: recurrence ?? this.recurrence,
      isPinned: isPinned ?? this.isPinned,
      hasReminder: hasReminder ?? this.hasReminder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'isDone': isDone,
      'category': category.name,
      'customCategoryId': customCategoryId,
      'priority': priority.name,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'recurrence': recurrence.name,
      'isPinned': isPinned,
      'hasReminder': hasReminder,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    final rawTitle = json['title']?.toString().trim();
    final rawDue = json['dueDate']?.toString();
    final rawCustomCat = json['customCategoryId']?.toString().trim();
    final rawSubtasks = json['subtasks'];

    final parsedSubtasks = rawSubtasks is List
        ? rawSubtasks
            .whereType<Map>()
            .map((item) => SubTask.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const <SubTask>[];

    return Task(
      id: (rawId == null || rawId.isEmpty)
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : rawId,
      title: (rawTitle == null || rawTitle.isEmpty) ? 'مهمة بدون عنوان' : rawTitle,
      note: json['note']?.toString() ?? '',
      isDone: json['isDone'] == true,
      category: TaskCategory.fromNameOrDefault(json['category']?.toString()),
      customCategoryId:
          (rawCustomCat == null || rawCustomCat.isEmpty) ? null : rawCustomCat,
      priority: TaskPriority.fromNameOrDefault(json['priority']?.toString()),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      dueDate: rawDue != null ? DateTime.tryParse(rawDue) : null,
      subtasks: parsedSubtasks,
      recurrence: RecurrenceType.fromNameOrDefault(json['recurrence']?.toString()),
      isPinned: json['isPinned'] == true,
      hasReminder: json['hasReminder'] == true,
    );
  }
}
