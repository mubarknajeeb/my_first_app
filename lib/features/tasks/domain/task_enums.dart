/// Pure-Dart task domain enums and Arabic labels.
library;

enum TaskCategory {
  work('عمل', '💼'),
  study('دراسة', '📚'),
  personal('شخصي', '🏠');

  final String label;
  final String icon;

  const TaskCategory(this.label, this.icon);

  static TaskCategory fromNameOrDefault(String? raw) {
    if (raw == null) return TaskCategory.personal;
    for (final value in TaskCategory.values) {
      if (value.name == raw) return value;
    }
    return TaskCategory.personal;
  }
}

enum TaskPriority {
  high('عالية', 3),
  medium('متوسطة', 2),
  low('منخفضة', 1);

  final String label;
  final int weight;

  const TaskPriority(this.label, this.weight);

  static TaskPriority fromNameOrDefault(String? raw) {
    if (raw == null) return TaskPriority.medium;
    for (final value in TaskPriority.values) {
      if (value.name == raw) return value;
    }
    return TaskPriority.medium;
  }
}

enum FilterType {
  all('الكل'),
  inProgress('قيد الإنجاز'),
  completed('المكتملة');

  final String label;

  const FilterType(this.label);
}

enum SortType {
  newest('الأحدث'),
  priorityHighFirst('الأولوية الأعلى'),
  dueDateSoonest('الأقرب موعداً');

  final String label;

  const SortType(this.label);
}

enum RecurrenceType {
  none('بدون تكرار'),
  daily('يومي'),
  weekly('أسبوعي'),
  monthly('شهري');

  final String label;

  const RecurrenceType(this.label);

  static RecurrenceType fromNameOrDefault(String? raw) {
    if (raw == null) return RecurrenceType.none;
    for (final value in RecurrenceType.values) {
      if (value.name == raw) return value;
    }
    return RecurrenceType.none;
  }

  /// Computes the next occurrence date preserving time of day.
  DateTime nextDateFrom(DateTime base) {
    switch (this) {
      case RecurrenceType.none:
        return base;
      case RecurrenceType.daily:
        return base.add(const Duration(days: 1));
      case RecurrenceType.weekly:
        return base.add(const Duration(days: 7));
      case RecurrenceType.monthly:
        final nextMonth = base.month == 12 ? 1 : base.month + 1;
        final nextYear = base.month == 12 ? base.year + 1 : base.year;
        final daysInTargetMonth = DateTime(nextYear, nextMonth + 1, 0).day;
        final clampedDay =
            base.day > daysInTargetMonth ? daysInTargetMonth : base.day;
        return DateTime(
          nextYear,
          nextMonth,
          clampedDay,
          base.hour,
          base.minute,
        );
    }
  }
}
