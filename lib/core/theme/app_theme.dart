import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds Material 3 light and dark themes for the app.
abstract final class AppTheme {
  static ThemeData light({int accentColorValue = 0xFF6C5CE7}) {
    final primary = AppColors.resolvePrimary(accentColorValue, false);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      surface: AppColors.surfaceLight,
    ).copyWith(primary: primary);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgLight,
      cardColor: AppColors.cardLight,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData dark({int accentColorValue = 0xFF6C5CE7}) {
    final primary = AppColors.resolvePrimary(accentColorValue, true);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      surface: AppColors.surfaceDark,
    ).copyWith(primary: primary);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgDark,
      cardColor: AppColors.cardDark,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
