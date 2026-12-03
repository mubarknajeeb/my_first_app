import 'package:flutter/material.dart';

/// Centralized color palette tokens for light and dark Material 3 themes.
abstract final class AppColors {
  // Light mode palette
  static const Color primaryLight = Color(0xFF6C5CE7);
  static const Color secondaryLight = Color(0xFFA29BFE);
  static const Color bgLight = Color(0xFFF8F7FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF2D2D2D);
  static const Color headerEndLight = Color(0xFF9C88FF);

  // Dark mode palette
  static const Color primaryDark = Color(0xFF8B7FFF);
  static const Color secondaryDark = Color(0xFF6C5CE7);
  static const Color bgDark = Color(0xFF0F0E1A);
  static const Color surfaceDark = Color(0xFF1A1830);
  static const Color cardDark = Color(0xFF1E1C35);
  static const Color textDark = Color(0xFFFFFFFF);
  static const Color headerEndDark = Color(0xFF4A3FA0);

  // Priority accents
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFFFA502);
  static const Color priorityLow = Color(0xFF2ED573);

  // Category accents
  static const Color categoryWork = Color(0xFF4ECDC4);
  static const Color categoryStudy = Color(0xFFFFBE76);
  static const Color categoryPersonal = Color(0xFFFF7675);

  /// Curated accent theme choices available in Settings.
  static const List<({String label, int colorValue})> accentOptions = [
    (label: 'بنفسجي ملكي', colorValue: 0xFF6C5CE7),
    (label: 'أزرق سماوي', colorValue: 0xFF0984E3),
    (label: 'أخضر زمردي', colorValue: 0xFF00B894),
    (label: 'مرجاني دافئ', colorValue: 0xFFE17055),
    (label: 'وردي حيوي', colorValue: 0xFFE84393),
  ];

  /// Returns an adjusted primary color suitable for light or dark surfaces.
  static Color resolvePrimary(int accentColorValue, bool isDark) {
    if (accentColorValue == 0xFF6C5CE7) {
      return isDark ? primaryDark : primaryLight;
    }
    final base = Color(accentColorValue);
    if (!isDark) return base;
    final hsl = HSLColor.fromColor(base);
    return hsl.withLightness((hsl.lightness + 0.14).clamp(0.45, 0.78)).toColor();
  }

  /// Returns a harmonious gradient end color for header cards.
  static Color resolveHeaderEnd(int accentColorValue, bool isDark) {
    if (accentColorValue == 0xFF6C5CE7) {
      return isDark ? headerEndDark : headerEndLight;
    }
    final primary = resolvePrimary(accentColorValue, isDark);
    final hsl = HSLColor.fromColor(primary);
    final shiftedHue = (hsl.hue + 18) % 360;
    final targetLightness = isDark
        ? (hsl.lightness - 0.18).clamp(0.22, 0.55)
        : (hsl.lightness + 0.12).clamp(0.45, 0.78);
    return hsl
        .withHue(shiftedHue)
        .withLightness(targetLightness)
        .toColor();
  }
}
