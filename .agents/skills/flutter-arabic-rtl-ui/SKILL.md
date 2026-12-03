---
name: flutter-arabic-rtl-ui
description: >-
  Build and review Arabic RTL Material 3 UI in my_first_app (TaskManagerApp)
  using Directionality, directional spacing and alignment, light/dark theme parity,
  Color.withAlpha instead of deprecated withOpacity, and responsive layouts across
  Android, Web, Windows, and iOS.
---

# Flutter Arabic RTL UI (`my_first_app`)

Tailored guide for developing and reviewing UI in `lib/main.dart` (`TaskManagerApp`, `HomeScreen`, `TaskFormSheet`, and `AppColors`).

## 1. Arabic RTL Layout Discipline

- **Root & overlay `Directionality`**:
  - `TaskManagerApp` wraps `HomeScreen` in `Directionality(textDirection: TextDirection.rtl, ...)`.
  - Routes pushed via `Navigator` (including `showModalBottomSheet` for `TaskFormSheet` and `showDialog`) mount above `MaterialApp.home`, so they do **not** inherit `home`'s `Directionality`. Always wrap modal/dialog roots in `Directionality(textDirection: TextDirection.rtl, ...)`—or set `MaterialApp.builder` if adding multiple routes.
- **Directional spacing, alignment, and borders**:
  - Prefer `EdgeInsetsDirectional` (e.g., `EdgeInsetsDirectional.only(end: 8)` in `_buildFilterChips` and `TaskFormSheet`), `AlignmentDirectional` (e.g., `AlignmentDirectional.centerEnd` in `Dismissible`), `BorderDirectional`, and `DismissDirection.endToStart`.
  - Avoid physical `left`/`right` properties in new or edited widgets. Existing physical usages in `lib/main.dart` to replace when touching those areas:
    - `SliverAppBar.actions` uses `EdgeInsets.only(left: 8)` instead of `EdgeInsetsDirectional.only(end: 8)`.
    - `_buildTaskCard` uses `Border(right: BorderSide(...))` instead of a direction-aware accent (`BorderDirectional(start: ...)` or clipped leading bar).
- **Text input & mixed BiDi strings**:
  - Set `textDirection: TextDirection.rtl` and `hintTextDirection: TextDirection.rtl` on `TextField` widgets (`_buildSearchBar`, `TaskFormSheet`) so Arabic text and hints align cleanly even when users type numbers or Latin characters.

## 2. Material 3 Light & Dark Theme Parity

- `TaskManagerApp` defines `_buildLightTheme()` and `_buildDarkTheme()` with `useMaterial3: true`, `ColorScheme.fromSeed(...)`, and `scaffoldBackgroundColor` (`AppColors.bgLight` / `AppColors.bgDark`), switched by `themeMode`.
- Keep all custom surfaces, text, shadows, and borders paired across both modes via `AppColors`:
  - **Light**: `primaryLight` (`0xFF6C5CE7`), `secondaryLight`, `bgLight`, `surfaceLight`, `cardLight`, text `Color(0xFF2D2D2D)`.
  - **Dark**: `primaryDark` (`0xFF8B7FFF`), `secondaryDark`, `bgDark`, `surfaceDark`, `cardDark`, text `Colors.white`.
  - **Semantic accents**: `categoryWork`, `categoryStudy`, `categoryPersonal`, `priorityHigh`, `priorityMedium`, `priorityLow`.
- **Single source of theme truth**: `HomeScreen` receives `isDarkMode`, whereas `TaskFormSheet` reads `Theme.of(context).brightness == Brightness.dark`. Prefer reading `Theme.of(context)` in new widgets so sheets, `SnackBar`s, and sub-widgets automatically stay in sync.
- Verify contrast for selected vs unselected states (`ChoiceChip` in `_buildFilterChips`, category/priority selectors in `TaskFormSheet`, completed task strikethrough text, and shadows).

## 3. Opacity Without Deprecations (`Color.withAlpha`)

- Never call deprecated `Color.withOpacity(double)` (flagged by `flutter_lints: ^6.0.0` configured in `analysis_options.yaml`).
- Always use `Color.withAlpha(int alpha)` (`0`–`255`), matching `lib/main.dart`:
  - `0.80` -> `204`, `0.70` -> `178`, `0.60` -> `153`, `0.50` -> `128`, `0.40` -> `102`, `0.30` -> `76`, `0.20` -> `51`, `0.15` -> `38`, `0.07` -> `18`, `0.05` -> `13`.
- Keep `const` or precomputed values clean and pass `flutter analyze` with zero deprecation warnings.

## 4. Responsive Cross-Platform Patterns (Android, Web, Windows, iOS)

Design updates to `HomeScreen` and `TaskFormSheet` so they work on touch phones and wide desktop/browser windows alike:

- **Android & iOS (compact touch viewports)**:
  - Keep `SafeArea` inside `_buildHeaderCard` and modal sheets.
  - Keep `MediaQuery.of(context).viewInsets.bottom + 24` and `SingleChildScrollView` in `TaskFormSheet` so the soft keyboard never causes bottom overflow.
  - Guard against horizontal overflow on narrow screens or larger system `textScaler`: use `Wrap(spacing: 8, runSpacing: 8)` (or horizontal `SingleChildScrollView`) if filter chips in `_buildFilterChips` or badge rows in `_buildTaskCard` grow beyond screen width, and avoid hard-capping text containers when `SliverAppBar(expandedHeight: 200)` scales.
- **Web & Windows (wide viewports, mouse, keyboard)**:
  - Constrain wide layouts instead of stretching cards across ultra-wide windows: wrap body sections (`_buildSearchBar`, `_buildFilterChips`, `SliverList` items) and `TaskFormSheet` content in a centered max-width container (e.g., `ConstrainedBox(maxWidth: 720)` or responsive `LayoutBuilder` breakpoints).
  - Do not rely solely on touch gestures: `Dismissible` swipe-to-delete works well on Android/iOS, so on Web/Windows keep pointer-accessible controls (`InkWell`, `IconButton` with Arabic `tooltip`, and an accessible delete or action option when extending task actions) plus keyboard submission (`onSubmitted: (_) => _save()` in `TaskFormSheet`).

## 5. Verification

Run from `c:\Users\Mubark\my_first_app`:
1. `flutter analyze` — confirm zero errors, warnings, or deprecation lints under `analysis_options.yaml`.
2. `flutter test` — confirm widget tests pass after UI edits.
3. Verify visually in both `ThemeMode.light` and `ThemeMode.dark`, RTL alignment (including `TaskFormSheet` and `SnackBar`), narrow mobile width with keyboard open, and wide Web/Windows window sizes.
