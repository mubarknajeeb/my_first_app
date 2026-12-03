# Flutter Project Rules (`my_first_app`)

Mandatory coding, UI, and cross-platform rules for `my_first_app` (`TaskManagerApp`).

## 1. Dart & Lint Baseline

- Target Dart SDK `^3.12.2` and `flutter_lints: ^6.0.0` (`pubspec.yaml`, `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`).
- Run `flutter analyze` and `flutter test` after code or test changes; do not leave analyzer errors, warnings, or deprecation lints.
- Always dispose `TextEditingController` and `AnimationController` instances (`_searchController`, `_fabAnimController`, `_titleController`) in `dispose()`.

## 2. Arabic RTL & Localization

- App UI and user-facing copy are Arabic (`'مدير المهام'`) with RTL layout (`TextDirection.rtl`).
- Ensure every screen, route, dialog, and modal bottom sheet (such as `TaskFormSheet` launched via `showModalBottomSheet`) runs inside `Directionality(textDirection: TextDirection.rtl, ...)`.
- Use directional layout APIs (`EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`, `DismissDirection.endToStart`) instead of physical `left`/`right` values.
- Set `textDirection: TextDirection.rtl` and `hintTextDirection: TextDirection.rtl` on text inputs (`TextField`).

## 3. Material 3, Theming & Color APIs

- Keep `useMaterial3: true` in both `_buildLightTheme()` and `_buildDarkTheme()`.
- Maintain full light/dark theme parity using `AppColors` tokens (`bgLight`/`bgDark`, `surfaceLight`/`surfaceDark`, `cardLight`/`cardDark`, `primaryLight`/`primaryDark`, plus category/priority colors) and readable contrast on both themes.
- Never use deprecated `Color.withOpacity(...)`; always use `Color.withAlpha(int)` (`0`–`255`).

## 4. Cross-Platform Compatibility (Android, Web, Windows, iOS)

- Keep shared code in `lib/` platform-agnostic; do not import `dart:io` or platform-specific packages directly into UI widgets without a cross-platform abstraction.
- Preserve keyboard safety (`MediaQuery.of(context).viewInsets`, `SingleChildScrollView`) and `SafeArea` for Android/iOS.
- Design layouts to scale cleanly to Web and Windows desktop widths (avoid unconstrained edge-to-edge stretch on wide windows, preserve `InkWell`/hover/tooltip affordances, and avoid touch-only interactions without pointer/keyboard equivalents).
- Avoid fixed heights or horizontal `Row`s that overflow under larger system text scaling or narrow viewports.
