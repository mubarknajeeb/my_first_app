import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/features/tasks/data/local_task_repository.dart';
import 'package:my_first_app/features/tasks/data/storage_backend.dart';
import 'package:my_first_app/features/tasks/presentation/screens/home_screen.dart';
import 'package:my_first_app/features/tasks/presentation/widgets/task_form_sheet.dart';
import 'package:my_first_app/main.dart';

class _TestStorageBackend implements StorageBackend {
  final Map<String, String> store = {};

  @override
  Future<String?> read(String key) async => store[key];

  @override
  Future<void> write(String key, String value) async {
    store[key] = value;
  }
}

void main() {
  testWidgets('Task Manager v2 smoke test & Arabic RTL defaults',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TaskManagerApp());
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(HomeScreen))),
      TextDirection.rtl,
    );
    expect(find.text('مدير المهام'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('ممارسة الرياضة'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('مراجعة تقرير المشروع'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('مراجعة تقرير المشروع'), findsOneWidget);
  });

  testWidgets('v2 Add task with subtasks & recurrence, filter, toggle, and swipe',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TaskManagerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('مهمة جديدة ✨'), findsOneWidget);

    final sheet = find.byType(TaskFormSheet);
    final saveButton = find.descendant(
      of: sheet,
      matching: find.text('إضافة المهمة'),
    );
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('الرجاء إدخال اسم المهمة'), findsOneWidget);

    final titleField = find.descendant(
      of: sheet,
      matching: find.widgetWithText(TextField, 'اسم المهمة'),
    );
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, 'كتابة الاختبارات');

    final subtaskField = find.descendant(
      of: sheet,
      matching: find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'إضافة خطوة فرعية...',
      ),
    );
    await tester.ensureVisible(subtaskField);
    await tester.enterText(subtaskField, 'اختبار الوحدة');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final dailyChip = find.descendant(
      of: sheet,
      matching: find.text('يومي'),
    );
    await tester.ensureVisible(dailyChip);
    await tester.tap(dailyChip);
    await tester.pumpAndSettle();

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('كتابة الاختبارات'), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget);
    expect(find.text('🔁 يومي'), findsOneWidget);
    expect(find.text('☑️ 0/1'), findsOneWidget);

    // Search and clear
    await tester.enterText(
      find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'ابحث عن مهمة...',
      ),
      'الاختبارات',
    );
    await tester.pumpAndSettle();
    expect(find.text('كتابة الاختبارات'), findsOneWidget);
    expect(find.text('ممارسة الرياضة'), findsNothing);

    await tester.tap(find.byIcon(Icons.clear_rounded));
    await tester.pumpAndSettle();
    expect(find.text('ممارسة الرياضة'), findsOneWidget);

    // Filter by Today
    await tester.tap(find.textContaining('اليوم ('));
    await tester.pumpAndSettle();
    expect(find.text('ممارسة الرياضة'), findsOneWidget);
    await tester.tap(find.textContaining('اليوم ('));
    await tester.pumpAndSettle();

    // Swipe-to-delete task '3' in RTL (endToStart drags left-to-right) and undo
    await tester.scrollUntilVisible(
      find.byKey(const Key('3')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('3')));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const Key('3')), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('تم حذف "ممارسة الرياضة"'), findsOneWidget);

    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('ممارسة الرياضة'), findsOneWidget);
  });

  testWidgets('v2 Focus timer, backup sheet, dark mode & restart persistence',
      (WidgetTester tester) async {
    final backend = _TestStorageBackend();
    final repo1 = LocalTaskRepository(backend: backend);

    await tester.pumpWidget(TaskManagerApp(repository: repo1));
    await tester.pumpAndSettle();

    // Open Pomodoro focus timer on first incomplete task
    await tester.tap(find.byTooltip('مؤقت التركيز').first);
    await tester.pumpAndSettle();
    expect(find.text('مؤقت التركيز ⏱️'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    await tester.tap(find.text('إتمام المهمة الآن'));
    await tester.pumpAndSettle();

    // Open Backup sheet
    await tester.tap(find.byTooltip('النسخ الاحتياطي'));
    await tester.pumpAndSettle();
    expect(find.text('النسخ الاحتياطي والاستعادة 💾'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Toggle dark mode
    await tester.tap(find.byIcon(Icons.nights_stay_rounded));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );

    // Open stats sheet and clear completed
    await tester.tap(find.byIcon(Icons.analytics_rounded));
    await tester.pumpAndSettle();
    expect(find.text('إحصائيات الإنجاز 📊'), findsOneWidget);

    final clearCompletedBtn = find.textContaining('مسح المهام المكتملة');
    await tester.ensureVisible(clearCompletedBtn);
    await tester.tap(clearCompletedBtn);
    await tester.pumpAndSettle();

    // Simulate full app restart
    final repo2 = LocalTaskRepository(backend: backend);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(TaskManagerApp(repository: repo2));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );
    expect(find.text('0 / 1'), findsOneWidget);
  });

  testWidgets('v2.1 Settings, About, Contact screens and Task Templates',
      (WidgetTester tester) async {
    final backend = _TestStorageBackend();
    final repo1 = LocalTaskRepository(backend: backend);

    await tester.pumpWidget(TaskManagerApp(repository: repo1));
    await tester.pumpAndSettle();

    // Open TaskFormSheet and apply a quick template
    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('💼 اجتماع عمل'));
    await tester.pumpAndSettle();

    final saveButton = find.descendant(
      of: find.byType(TaskFormSheet),
      matching: find.text('إضافة المهمة'),
    );
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('اجتماع الفريق الأسبوعي'), findsOneWidget);

    // Open Settings screen
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);

    // Toggle compact mode & pick 15 minute focus preset
    await tester.tap(find.text('العرض المدمج للبطاقات'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('15 دقيقة'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('15 دقيقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15 دقيقة'));
    await tester.pumpAndSettle();

    // Navigate to About screen
    await tester.scrollUntilVisible(
      find.text('حول التطبيق'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('حول التطبيق'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حول التطبيق'));
    await tester.pumpAndSettle();
    expect(find.text('الإصدار 2.1.0 (3)'), findsOneWidget);
    expect(find.text('المميزات الرئيسية ✨'), findsOneWidget);

    // Navigate to Contact screen from About
    await tester.scrollUntilVisible(
      find.text('تواصل مع المطور'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('تواصل مع المطور'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تواصل مع المطور'));
    await tester.pumpAndSettle();
    expect(find.text('تواصل معي'), findsOneWidget);
    expect(find.text('قنوات التواصل المباشر'), findsOneWidget);

    // Validate empty feedback message
    await tester.scrollUntilVisible(
      find.text('نسخ الرسالة'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('نسخ الرسالة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نسخ الرسالة'));
    await tester.pumpAndSettle();
    expect(find.text('الرجاء كتابة رسالتك أولاً'), findsOneWidget);

    // Pop back to HomeScreen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify default 15-minute focus preset takes effect on FocusTimerSheet
    await tester.tap(find.byTooltip('مؤقت التركيز').first);
    await tester.pumpAndSettle();
    expect(find.text('15:00'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Verify settings persisted across app restart
    final repo2 = LocalTaskRepository(backend: backend);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(TaskManagerApp(repository: repo2));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('مؤقت التركيز').first);
    await tester.pumpAndSettle();
    expect(find.text('15:00'), findsOneWidget);
  });
}
