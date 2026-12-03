---
name: flutter-persistence-testing
description: >-
  Cross-platform local persistence and automated testing workflow for
  my_first_app. Use when adding local storage for Task items or theme mode
  across Android, iOS, Web, and Windows, or when writing and running unit and
  widget tests for Arabic RTL flows, search, filtering, swipe-to-delete,
  TaskFormSheet editing, and dark/light mode.
---

# Cross-Platform Persistence & Testing for `my_first_app`

Use this skill when adding durable local storage or expanding automated test coverage for `my_first_app`.

## 1. Current Baseline

- `pubspec.yaml` declares only `flutter` and `cupertino_icons: ^1.0.8` under `dependencies`, and `flutter_test` + `flutter_lints: ^6.0.0` under `dev_dependencies`. No persistence package is installed yet.
- `lib/main.dart` stores `_tasks` in memory inside `_HomeScreenState` and `_isDarkMode` inside `_TaskManagerAppState`. Both reset on app restart.
- `test/widget_test.dart` contains only `'Task Manager app smoke test'`, which pumps `const TaskManagerApp()` and checks `find.text('مدير المهام')`.

---

## 2. Adding Cross-Platform Persistence Safely

### Choose the Right Storage Mechanism
- **Default Choice (`shared_preferences`)**: Works out of the box across **Android, iOS, Web (`localStorage`), and Windows (`AppData`)** with one API—ideal for `my_first_app`'s JSON task list and `_isDarkMode` boolean without native SQLite FFI setup.
- **When to Consider SQLite (`sqflite` / `drift`)**: Only if tasks grow to thousands of records or require relational queries. Note that `sqflite` requires additional packages (`sqflite_common_ffi` for Windows, `sqflite_common_ffi_web` for Web).
- **Avoid `dart:io` `File` in Shared Code**: Direct `dart:io` file reads/writes break Web compilation.

### Implementation Rules
1. **Keep a Storage Abstraction**:
   - Define an abstract `TaskRepository` (or `TaskStorage`) so `HomeScreen` / `TaskController` does not depend directly on `SharedPreferences`.
   - Keep an `InMemoryTaskRepository` for widget tests and fast previews.
   - Allow `TaskManagerApp({super.key, TaskRepository? repository})` so `const TaskManagerApp()` in `test/widget_test.dart` continues to compile with zero required arguments.
2. **Make `Task` Serialization Defensive**:
   - Serialize `createdAt` with `.toIso8601String()` and deserialize with `DateTime.tryParse(...) ?? DateTime.now()`.
   - Serialize `TaskCategory` and `TaskPriority` with `.name` and decode with `.byName` wrapped in a safe fallback (`TaskCategory.personal`, `TaskPriority.medium`) so future enum additions never crash existing users.
   - Wrap `jsonDecode` in `try/catch` inside `loadTasks()`; on corrupt or unreadable data, fall back safely instead of throwing an unhandled startup exception.
3. **Seed Data Once, Not Every Launch**:
   - Distinguish "key not present yet" (`null` -> seed initial tasks or empty state intentionally) from "user deleted all tasks" (`[]` -> stay empty).
4. **Persist Theme Preference**:
   - Store `_isDarkMode` alongside tasks (e.g., a boolean preference key) and load initial state asynchronously without blocking `runApp` on slow disk I/O—or await initialization in `main()` with `WidgetsFlutterBinding.ensureInitialized()` wrapped in error handling.
5. **Android / Windows Build Impact Check**:
   - Adding a plugin like `shared_preferences` to `pubspec.yaml` triggers Android Gradle dependency resolution on the next Android build. Run `flutter pub get` and verify `flutter analyze` and target builds afterward.

---

## 3. Automated Testing Strategy

### A. Unit Tests (`test/unit/`)
Test pure Dart logic without pumping widgets:
- **`Task` model**: `copyWith` preserves `id` and `createdAt` while updating `title`, `category`, `priority`, and `isDone`; `toJson`/`fromJson` round-trip; unknown enum string falls back safely.
- **Filtering & Search**: Combining `FilterType.all`, `FilterType.inProgress`, `FilterType.completed` with case-insensitive `searchQuery`.
- **Progress math**: Empty task list returns `0` (`_tasks.isEmpty ? 0 : _completedCount / _tasks.length`) without dividing by zero; partial/full completion ratios match expected fractions.
- **Repository behavior**: Add, toggle, edit, delete, undo/restore, and corrupt-JSON recovery.

### B. Widget Tests (`test/widget_test.dart` or `test/widget/`)
Pump `const TaskManagerApp()` (or `MaterialApp` + `Directionality(textDirection: TextDirection.rtl, ...)` when testing `HomeScreen` or `TaskFormSheet` directly). Use `await tester.pumpAndSettle()` after animations (`AnimatedSwitcher`, `AnimatedContainer`, `TweenAnimationBuilder`, bottom sheet transitions).

Cover these critical flows using the real Arabic strings and widgets in `lib/main.dart`:

1. **Arabic RTL & Initial Seed State**:
   - Verify `Directionality.of(tester.element(find.byType(HomeScreen)))` is `TextDirection.rtl`.
   - Verify `'مدير المهام'`, initial counter `'1 / 3'`, `'33%'`, and the 3 seed titles (`'مراجعة تقرير المشروع'`, `'دراسة الفصل الخامس'`, `'ممارسة الرياضة'`) render.

2. **Add Task Flow (`TaskFormSheet`)**:
   - Tap `find.text('مهمة جديدة')` (or `find.byIcon(Icons.add_rounded)`), then `pumpAndSettle()`.
   - Verify `'مهمة جديدة ✨'` is visible.
   - Verify submitting an empty/whitespace title into `'اسم المهمة'` does not close the sheet or add a task.
   - Enter a title with `tester.enterText(...)`, optionally select category (`'عمل'`, `'دراسة'`, `'شخصي'`) and priority (`'عالية'`, `'متوسطة'`, `'منخفضة'`), tap `'إضافة المهمة'`, `pumpAndSettle()`, and assert the new task appears at the top of the list.

3. **Edit Task Flow (`TaskFormSheet`)**:
   - Tap a task card or its `find.byTooltip('تعديل')` (`Icons.edit_note_rounded`), `pumpAndSettle()`.
   - Verify `'تعديل المهمة ✏️'` and pre-filled title appear.
   - Change title/category/priority, tap `'حفظ التعديلات'`, `pumpAndSettle()`, and assert the updated task replaces the old values while keeping its completion state.

4. **Search & Clear Flow**:
   - Enter text in the search `TextField` (`find.widgetWithText(TextField, 'ابحث عن مهمة...')` or by hint text), `pumpAndSettle()`, and confirm non-matching tasks disappear.
   - Tap `find.byIcon(Icons.clear_rounded)`, `pumpAndSettle()`, and confirm all tasks under the active `FilterType` return.

5. **Filter Chips Flow**:
   - Tap `ChoiceChip` labels `'قيد الإنجاز'`, `'المكتملة'`, and `'الكل'`, `pumpAndSettle()`, and assert only matching tasks render (or `'لا توجد مهام'` empty state when filtered list is empty).

6. **Completion Toggle & Progress Header**:
   - Tap the custom circular checkbox on an incomplete task (or add a `Key` / `Semantics` label to `_buildCheckbox` when refactoring so tests don't rely on fragile tree queries), `pumpAndSettle()`, and assert `'المهام المكتملة'` count and percentage update.

7. **Swipe-to-Delete & Undo (`SnackBar`)**:
   - `HomeScreen` wraps each card in `Dismissible(key: Key(task.id), direction: DismissDirection.endToStart, ...)` inside an RTL tree.
   - In `TextDirection.rtl`, `end` is on the left and `start` is on the right, so `DismissDirection.endToStart` requires dragging left-to-right (`const Offset(500, 0)`), not right-to-left.
   - After `tester.drag(find.byKey(const Key('2')), const Offset(500, 0))` and `pumpAndSettle()`, verify `'تم حذف "دراسة الفصل الخامس"'` appears in the `SnackBar`, tap `find.text('تراجع')`, `pumpAndSettle()`, and confirm the task is restored.

8. **Light / Dark Theme Toggle**:
   - Initially `_isDarkMode` is `false`: `find.byIcon(Icons.nights_stay_rounded)` (tooltip `'الوضع الليلي'`) is shown.
   - Tap it and `pumpAndSettle()`: verify `find.byIcon(Icons.wb_sunny_rounded)` (tooltip `'الوضع النهاري'`) appears and `Theme.of(tester.element(find.byType(HomeScreen))).brightness` becomes `Brightness.dark`.

9. **Persistence Isolation in Tests**:
   - When using `shared_preferences`, call `SharedPreferences.setMockInitialValues({});` in `setUp()` before pumping widgets so tests never depend on host disk state.
   - Avoid `tester.pumpAndSettle()` timeouts on infinite animations (currently `HomeScreen` animations are finite: 300ms FAB scale, 400ms `AnimatedSwitcher`, 700ms `TweenAnimationBuilder`).

---

## 4. Verification Commands

Run these from `c:\Users\Mubark\my_first_app` after every change:

```powershell
flutter analyze
flutter test
```

For targeted test debugging or coverage:

```powershell
flutter test test/widget_test.dart
flutter test --coverage
```
