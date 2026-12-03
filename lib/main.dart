import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/tasks/data/in_memory_task_repository.dart';
import 'features/tasks/data/local_task_repository.dart';
import 'features/tasks/data/notification_service.dart';
import 'features/tasks/domain/task_repository.dart';
import 'features/tasks/presentation/screens/home_screen.dart';
import 'features/tasks/presentation/state/task_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    TaskManagerApp(
      repository: LocalTaskRepository(),
      notificationScheduler: AndroidNotificationScheduler(),
    ),
  );
}

/// Root widget bootstrapping RTL Material 3 themes, persistence, and notifications.
class TaskManagerApp extends StatefulWidget {
  final TaskRepository? repository;
  final TaskNotificationScheduler notificationScheduler;

  const TaskManagerApp({
    super.key,
    this.repository,
    this.notificationScheduler = const NoopNotificationScheduler(),
  });

  @override
  State<TaskManagerApp> createState() => _TaskManagerAppState();
}

class _TaskManagerAppState extends State<TaskManagerApp> {
  late final TaskController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TaskController(
      repository: widget.repository ?? InMemoryTaskRepository(),
      scheduler: widget.notificationScheduler,
    );
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'مدير المهام',
          theme: AppTheme.light(accentColorValue: _controller.accentColorValue),
          darkTheme:
              AppTheme.dark(accentColorValue: _controller.accentColorValue),
          themeMode: _controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(controller: _controller),
          ),
        );
      },
    );
  }
}
