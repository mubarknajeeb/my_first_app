import '../domain/task.dart';
import '../domain/task_enums.dart';

/// Default initial tasks shown on first launch when no saved data exists yet.
List<Task> buildDefaultSeedTasks([DateTime? referenceNow]) {
  final now = referenceNow ?? DateTime.now();
  return [
    Task(
      id: '1',
      title: 'مراجعة تقرير المشروع',
      note: 'التأكد من الأرقام النهائية قبل التسليم',
      isDone: true,
      category: TaskCategory.work,
      priority: TaskPriority.high,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    Task(
      id: '2',
      title: 'دراسة الفصل الخامس',
      note: 'تلخيص أهم النقاط وحل التمارين',
      isDone: false,
      category: TaskCategory.study,
      priority: TaskPriority.medium,
      createdAt: now.subtract(const Duration(hours: 2)),
      dueDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
    ),
    Task(
      id: '3',
      title: 'ممارسة الرياضة',
      note: '30 دقيقة مشي أو تمارين منزلية',
      isDone: false,
      category: TaskCategory.personal,
      priority: TaskPriority.low,
      createdAt: now,
      dueDate: DateTime(now.year, now.month, now.day),
    ),
  ];
}
