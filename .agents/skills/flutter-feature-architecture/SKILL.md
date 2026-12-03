---
name: flutter-feature-architecture
description: >-
  Guides refactoring and extending my_first_app from a single-file lib/main.dart
  into modular, cross-platform Flutter layers (models, repositories, state
  management, theme, and widgets) compatible with Android, Web, Windows, and iOS.
  Use when splitting lib/main.dart, adding new task features, introducing
  repositories or state controllers, or reviewing module boundaries in my_first_app.
---

# Flutter Feature Architecture for `my_first_app`

Use this skill to evolve `my_first_app` cleanly from its current single-file prototype in `lib/main.dart` into testable, cross-platform modules without breaking existing behavior or `test/widget_test.dart`.

## 1. Current Codebase Baseline

Everything currently lives in `lib/main.dart` (1,101 lines) with minimal dependencies in `pubspec.yaml` (`flutter`, `cupertino_icons: ^1.0.8`, `flutter_test`, `flutter_lints: ^6.0.0`):

- **Models & Enums**: `TaskCategory` (`work`, `study`, `personal`), `TaskPriority` (`high`, `medium`, `low`), `FilterType` (`all`, `inProgress`, `completed`), and `Task` (`id`, `title`, `isDone`, `category`, `priority`, `createdAt`, `copyWith`).
- **Design Tokens & Helpers**: `AppColors`, `categoryLabel`, `categoryIcon`, `categoryColor`, `priorityLabel`, `priorityColor`.
- **App Shell**: `TaskManagerApp` (`_TaskManagerAppState` holds `_isDarkMode` and `_toggleTheme`, configures `MaterialApp` with `_buildLightTheme()`, `_buildDarkTheme()`, and wraps `HomeScreen` in `Directionality(textDirection: TextDirection.rtl, ...)`).
- **Main Screen**: `HomeScreen` (`_HomeScreenState` owns the in-memory `_tasks` list, `_searchController`, `_currentFilter`, `_searchQuery`, `_fabAnimController`, filtering/progress getters, CRUD methods `_addTask`, `_toggleTask`, `_deleteTask`, `_editTask`, and UI builders).
- **Modal Form**: `TaskFormSheet` (`_TaskFormSheetState` handles add/edit form validation and invokes `onSave(Task)`).

### Key Structural Coupling to Resolve
1. `Task` has mutable fields (`String title`, `bool isDone`, etc.) and `_toggleTask` mutates `_tasks[idx].isDone` in place.
2. `_tasks` and seed items are hardcoded inside `_HomeScreenState`, preventing persistence injection or isolated unit tests.
3. UI helper methods (`_buildHeaderCard`, `_buildSearchBar`, `_buildFilterChips`, `_buildTaskCard`, `_buildEmptyState`) are private methods on `_HomeScreenState` instead of reusable widgets.
4. Light/dark colors are resolved via inline `isDark ? ... : ...` checks inside `HomeScreen` and `TaskFormSheet` rather than centralized `ThemeData` / `ColorScheme` extensions.

---

## 2. Target Cross-Platform Module Structure

Organize `lib/` by core infrastructure and feature slice while keeping `lib/main.dart` as a thin composition root:

```text
lib/
├── main.dart                                  # Thin entrypoint & TaskManagerApp bootstrap
├── core/
│   ├── theme/
│   │   ├── app_colors.dart                    # AppColors palette tokens
│   │   └── app_theme.dart                     # Light & dark ThemeData builders
│   └── widgets/
│       └── rtl_responsive_container.dart      # Max-width centering for Web/Windows
└── features/
    └── tasks/
        ├── domain/
        │   ├── task.dart                      # Immutable Task model + copyWith + JSON
        │   ├── task_enums.dart                # TaskCategory, TaskPriority, FilterType + labels
        │   └── task_repository.dart           # Abstract TaskRepository contract
        ├── data/
        │   ├── in_memory_task_repository.dart # Seeded in-memory repo (tests & fallback)
        │   └── local_task_repository.dart     # Cross-platform persistent repo (when added)
        └── presentation/
            ├── state/
            │   └── task_controller.dart       # ChangeNotifier managing tasks, filter, search
            ├── screens/
            │   └── home_screen.dart           # HomeScreen consuming TaskController
            └── widgets/
                ├── task_header_card.dart      # Sliver header + circular/linear progress
                ├── task_search_bar.dart       # Search input + clear button
                ├── task_filter_chips.dart     # ChoiceChip filter bar
                ├── task_card.dart             # Dismissible task row + badges + checkbox
                ├── task_empty_state.dart      # Empty state view
                └── task_form_sheet.dart       # TaskFormSheet modal bottom sheet
```

---

## 3. Step-by-Step Refactoring Procedure

Refactor incrementally so `flutter analyze` and `flutter test` pass after every step.

### Step 1: Extract Theme & Color Mapping
1. Move `AppColors` to `lib/core/theme/app_colors.dart` and `_buildLightTheme` / `_buildDarkTheme` to `lib/core/theme/app_theme.dart`.
2. Map `surface`, `cardColor`, and text colors into `ThemeData` (`colorScheme`, `cardTheme`, `scaffoldBackgroundColor`) so widgets read `Theme.of(context)` instead of passing `isDark`, `cardColor`, `textColor`, and `primary` through every helper method.
3. Keep `categoryColor(TaskCategory)` and `priorityColor(TaskPriority)` in a UI presentation helper (e.g., `task_visuals.dart`), separated from pure-Dart domain models.

### Step 2: Make `Task` Immutable and Serializable
1. Convert `Task` fields (`id`, `title`, `isDone`, `category`, `priority`, `createdAt`) to `final`.
2. Keep `Task.copyWith` pure and returning a new `Task` instance (never mutate `task.isDone = !task.isDone` in place).
3. Add `Map<String, dynamic> toJson()` and `factory Task.fromJson(Map<String, dynamic> json)` when preparing for persistence (see the `flutter-persistence-testing` skill).
4. Keep `TaskCategory`, `TaskPriority`, and `FilterType` in pure Dart without `package:flutter/material.dart` imports so domain tests run without widget bindings.

### Step 3: Introduce `TaskRepository` Boundary
1. Define an abstract `TaskRepository` with async methods (e.g., `Future<List<Task>> loadTasks()`, `Future<void> saveTasks(List<Task> tasks)` or per-item CRUD).
2. Extract the 3 initial seed tasks currently in `_HomeScreenState._tasks` into `InMemoryTaskRepository` (or an explicit seed helper) so production storage and tests can inject distinct repositories.
3. Never import `dart:io` in `domain/` or `presentation/`. Any platform-specific storage details must stay behind `TaskRepository` in `data/` so Android, iOS, Web, and Windows all compile from the same shared UI and controller code.

### Step 4: Extract `TaskController` State Management
1. Prefer Flutter's built-in `ChangeNotifier` + `ListenableBuilder` / `AnimatedBuilder` first—it requires **zero** new dependencies in `pubspec.yaml`. (If the project later adopts Riverpod or Bloc, swap only the controller/provider wiring; `Task` and `TaskRepository` remain unchanged.)
2. Move `_tasks`, `_currentFilter`, `_searchQuery`, `filteredTasks`, `completedCount`, `progress`, and task operations (`addTask`, `toggleTask`, `updateTask`, `deleteTask`, `restoreTask`) into `TaskController`.
3. Keep `BuildContext` and `ScaffoldMessenger` **out** of `TaskController`: `deleteTask(id)` should update state and return the removed `Task` (plus original index) so `HomeScreen` displays the `'تم حذف "${task.title}"'` `SnackBar` and triggers `restoreTask` on `'تراجع'`.

### Step 5: Split `HomeScreen` and `TaskFormSheet` Widgets
1. Extract `_buildHeaderCard`, `_buildSearchBar`, `_buildFilterChips`, `_buildTaskCard`, and `_buildEmptyState` into focused `StatelessWidget` classes accepting explicit data and callbacks (`VoidCallback`, `ValueChanged<String>`, `ValueChanged<FilterType>`).
2. Keep `HomeScreen` focused on layout composition (`CustomScrollView`, `SliverAppBar`, `FloatingActionButton.extended`), `AnimationController` lifecycle (`_fabAnimController`), and modal/snackbar orchestration (`showModalBottomSheet`, `ScaffoldMessenger`).
3. Keep `TaskManagerApp` constructible with optional injected dependencies (`const TaskManagerApp({super.key, ...})`) so `test/widget_test.dart` continues to work with `await tester.pumpWidget(const TaskManagerApp())` without required parameters.

---

## 4. Cross-Platform Layout & Navigation Guardrails

- **Web & Windows (Wide Viewports)**: Constrain main feed width (e.g., `maxWidth: 720` centered) and constrain `showModalBottomSheet` width (`constraints: const BoxConstraints(maxWidth: 560)`) so `TaskFormSheet` does not stretch across wide desktop monitors.
- **Mobile (Android & iOS)**: Preserve `SafeArea` inside the header, `isScrollControlled: true` on `showModalBottomSheet`, and `MediaQuery.viewInsetsOf(context).bottom` padding inside `TaskFormSheet` so the on-screen keyboard does not cover `'إضافة المهمة'` / `'حفظ التعديلات'`.
- **RTL Consistency**: Keep `Directionality(textDirection: TextDirection.rtl, ...)` at the app root (`TaskManagerApp`) and modal root (`TaskFormSheet`), and use directional spacing (`EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`) when refactoring `_buildTaskCard` and `_buildFilterChips`.

---

## 5. Verification Checklist

After each refactoring step, run:

1. `flutter analyze` — confirm zero analyzer warnings or errors (especially under `flutter_lints: ^6.0.0`).
2. `flutter test` — confirm `test/widget_test.dart` (`TaskManagerApp` smoke test) and all unit/widget tests pass.
3. Verify no `dart:io` or mobile-only imports leaked into `domain/` or `presentation/` if targeting Web (`flutter build web` or `flutter test`).
