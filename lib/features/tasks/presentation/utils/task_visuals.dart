import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';
import '../../domain/task_enums.dart';

/// UI color and Arabic formatting helpers separated from pure-Dart domain models.
abstract final class TaskVisuals {
  static Color categoryColor(TaskCategory category) {
    return switch (category) {
      TaskCategory.work => AppColors.categoryWork,
      TaskCategory.study => AppColors.categoryStudy,
      TaskCategory.personal => AppColors.categoryPersonal,
    };
  }

  static Color priorityColor(TaskPriority priority) {
    return switch (priority) {
      TaskPriority.high => AppColors.priorityHigh,
      TaskPriority.medium => AppColors.priorityMedium,
      TaskPriority.low => AppColors.priorityLow,
    };
  }

  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatDueDateLabel(Task task, [DateTime? referenceNow]) {
    final due = task.dueDate;
    if (due == null) return '';
    final now = referenceNow ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final diffDays = dueDay.difference(today).inDays;

    String dayPart;
    if (diffDays == 0) {
      dayPart = 'اليوم';
    } else if (diffDays == 1) {
      dayPart = 'غداً';
    } else if (diffDays == -1) {
      dayPart = 'أمس';
    } else {
      final day = due.day.toString().padLeft(2, '0');
      final month = due.month.toString().padLeft(2, '0');
      dayPart = due.year == now.year ? '$day/$month' : '$day/$month/${due.year}';
    }

    if (due.hour != 0 || due.minute != 0) {
      return '$dayPart · ${formatTime(due)}';
    }
    return dayPart;
  }

  static Color dueDateColor(Task task, Color primary, [DateTime? referenceNow]) {
    if (task.isOverdue(referenceNow)) return AppColors.priorityHigh;
    if (task.isDueToday(referenceNow)) return AppColors.priorityMedium;
    return primary;
  }
}
