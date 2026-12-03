import 'task_enums.dart';

/// Pure-Dart persisted user preferences and productivity counters.
class AppSettings {
  static const int defaultAccentColorValue = 0xFF6C5CE7;
  static const int minFocusMinutes = 5;
  static const int maxFocusMinutes = 90;

  final bool isDarkMode;
  final int accentColorValue;
  final bool compactMode;
  final bool confirmDelete;
  final bool showCompletedTasks;
  final SortType defaultSortType;
  final int defaultFocusMinutes;
  final int completedFocusSessions;
  final int totalFocusMinutes;

  const AppSettings({
    this.isDarkMode = false,
    this.accentColorValue = defaultAccentColorValue,
    this.compactMode = false,
    this.confirmDelete = false,
    this.showCompletedTasks = true,
    this.defaultSortType = SortType.newest,
    this.defaultFocusMinutes = 25,
    this.completedFocusSessions = 0,
    this.totalFocusMinutes = 0,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    int? accentColorValue,
    bool? compactMode,
    bool? confirmDelete,
    bool? showCompletedTasks,
    SortType? defaultSortType,
    int? defaultFocusMinutes,
    int? completedFocusSessions,
    int? totalFocusMinutes,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      compactMode: compactMode ?? this.compactMode,
      confirmDelete: confirmDelete ?? this.confirmDelete,
      showCompletedTasks: showCompletedTasks ?? this.showCompletedTasks,
      defaultSortType: defaultSortType ?? this.defaultSortType,
      defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
      completedFocusSessions:
          completedFocusSessions ?? this.completedFocusSessions,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'accentColorValue': accentColorValue,
      'compactMode': compactMode,
      'confirmDelete': confirmDelete,
      'showCompletedTasks': showCompletedTasks,
      'defaultSortType': defaultSortType.name,
      'defaultFocusMinutes': defaultFocusMinutes,
      'completedFocusSessions': completedFocusSessions,
      'totalFocusMinutes': totalFocusMinutes,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawAccent = json['accentColorValue'];
    final rawFocusMins = json['defaultFocusMinutes'];
    final rawSessions = json['completedFocusSessions'];
    final rawTotalMins = json['totalFocusMinutes'];

    final parsedFocus = rawFocusMins is int
        ? rawFocusMins.clamp(minFocusMinutes, maxFocusMinutes)
        : 25;

    return AppSettings(
      isDarkMode: json['isDarkMode'] == true,
      accentColorValue:
          rawAccent is int ? rawAccent : defaultAccentColorValue,
      compactMode: json['compactMode'] == true,
      confirmDelete: json['confirmDelete'] == true,
      showCompletedTasks: json['showCompletedTasks'] != false,
      defaultSortType: _parseSortType(json['defaultSortType']?.toString()),
      defaultFocusMinutes: parsedFocus,
      completedFocusSessions:
          rawSessions is int && rawSessions >= 0 ? rawSessions : 0,
      totalFocusMinutes:
          rawTotalMins is int && rawTotalMins >= 0 ? rawTotalMins : 0,
    );
  }

  static SortType _parseSortType(String? raw) {
    if (raw == null) return SortType.newest;
    for (final value in SortType.values) {
      if (value.name == raw) return value;
    }
    return SortType.newest;
  }
}
