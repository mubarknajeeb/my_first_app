import 'package:flutter/services.dart';

import '../domain/task.dart';

/// Abstraction over local reminder scheduling so tests and non-Android hosts stay decoupled.
abstract class TaskNotificationScheduler {
  Future<void> requestPermission();
  Future<void> syncTaskReminder(Task task);
  Future<void> cancelTaskReminder(String taskId);
}

class NoopNotificationScheduler implements TaskNotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> syncTaskReminder(Task task) async {}
}

class AndroidNotificationScheduler implements TaskNotificationScheduler {
  static const MethodChannel _channel = MethodChannel(
    'com.example.my_first_app/notifications',
  );

  int _notificationIdFor(String taskId) => taskId.hashCode & 0x7FFFFFFF;

  @override
  Future<void> requestPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestPermission');
    } on MissingPluginException {
      // Ignored on platforms/tests without native Android notification channel.
    } catch (_) {
      // Ignore permission query errors safely.
    }
  }

  @override
  Future<void> syncTaskReminder(Task task) async {
    final due = task.dueDate;
    if (task.isDone || !task.hasReminder || due == null) {
      await cancelTaskReminder(task.id);
      return;
    }
    if (due.isBefore(DateTime.now())) {
      return;
    }

    try {
      await requestPermission();
      await _channel.invokeMethod<bool>('scheduleReminder', {
        'id': _notificationIdFor(task.id),
        'title': 'تذكير: ${task.title}',
        'body': task.note.trim().isNotEmpty
            ? task.note.trim()
            : 'حان موعد تنفيذ هذه المهمة (${task.priority.label})',
        'triggerAtMillis': due.millisecondsSinceEpoch,
      });
    } on MissingPluginException {
      // Ignored outside Android runtime.
    } catch (_) {
      // Avoid breaking task saves if OS alarm scheduling rejects an alarm.
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    try {
      await _channel.invokeMethod<bool>('cancelReminder', {
        'id': _notificationIdFor(taskId),
      });
    } on MissingPluginException {
      // Ignored outside Android runtime.
    } catch (_) {
      // Ignore safely.
    }
  }
}
