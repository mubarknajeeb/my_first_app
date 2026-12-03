import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';
import '../../domain/task_enums.dart';
import '../utils/task_visuals.dart';

/// Filter bar supporting Today focus, status, built-in & custom categories, and priority.
class TaskFilterBar extends StatelessWidget {
  final FilterType statusFilter;
  final TaskCategory? categoryFilter;
  final String? customCategoryFilter;
  final List<CustomCategory> customCategories;
  final TaskPriority? priorityFilter;
  final bool todayOnlyFilter;
  final int todayCount;
  final bool hasActiveFilters;
  final ValueChanged<FilterType> onStatusChanged;
  final ValueChanged<TaskCategory?> onCategoryChanged;
  final ValueChanged<String?> onCustomCategoryChanged;
  final ValueChanged<TaskPriority?> onPriorityChanged;
  final VoidCallback onToggleTodayOnly;
  final VoidCallback onAddCustomCategory;
  final VoidCallback onClearFilters;

  const TaskFilterBar({
    super.key,
    required this.statusFilter,
    required this.categoryFilter,
    required this.customCategoryFilter,
    required this.customCategories,
    required this.priorityFilter,
    required this.todayOnlyFilter,
    required this.todayCount,
    required this.hasActiveFilters,
    required this.onStatusChanged,
    required this.onCategoryChanged,
    required this.onCustomCategoryChanged,
    required this.onPriorityChanged,
    required this.onToggleTodayOnly,
    required this.onAddCustomCategory,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final chipBg = isDark ? AppColors.cardDark : Colors.grey.shade100;
    final idleText = isDark ? Colors.white70 : Colors.black54;
    final allCategoriesSelected =
        categoryFilter == null && customCategoryFilter == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FilterChip(
                  avatar: Icon(
                    Icons.today_rounded,
                    size: 16,
                    color: todayOnlyFilter ? Colors.white : primary,
                  ),
                  label: Text(
                    'اليوم ($todayCount)',
                    style: TextStyle(
                      color: todayOnlyFilter ? Colors.white : idleText,
                      fontWeight:
                          todayOnlyFilter ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                  selected: todayOnlyFilter,
                  selectedColor: primary,
                  backgroundColor: chipBg,
                  showCheckmark: false,
                  side: BorderSide(
                    color: todayOnlyFilter ? primary : Colors.transparent,
                  ),
                  onSelected: (_) => onToggleTodayOnly(),
                ),
              ),
              ...FilterType.values.map((filter) {
                final isSelected = statusFilter == filter;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(
                      filter.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : idleText,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: primary,
                    backgroundColor: chipBg,
                    side: BorderSide(
                      color: isSelected ? primary : Colors.transparent,
                    ),
                    onSelected: (_) => onStatusChanged(filter),
                  ),
                );
              }),
              if (hasActiveFilters)
                ActionChip(
                  avatar: Icon(Icons.filter_alt_off_rounded,
                      size: 16, color: primary),
                  label: Text(
                    'مسح الفلاتر',
                    style: TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: primary.withAlpha(26),
                  side: BorderSide(color: primary.withAlpha(76)),
                  onPressed: onClearFilters,
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(
                    'كل التصنيفات',
                    style: TextStyle(
                      color: allCategoriesSelected ? Colors.white : idleText,
                      fontWeight: allCategoriesSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                  selected: allCategoriesSelected,
                  selectedColor: primary,
                  backgroundColor: chipBg,
                  side: BorderSide(
                    color: allCategoriesSelected ? primary : Colors.transparent,
                  ),
                  onSelected: (_) => onCategoryChanged(null),
                ),
              ),
              ...TaskCategory.values.map((category) {
                final isSelected =
                    customCategoryFilter == null && categoryFilter == category;
                final color = TaskVisuals.categoryColor(category);
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(
                      '${category.icon} ${category.label}',
                      style: TextStyle(
                        color: isSelected ? color : idleText,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: color.withAlpha(38),
                    backgroundColor: chipBg,
                    side: BorderSide(
                      color: isSelected ? color : Colors.transparent,
                    ),
                    onSelected: (_) =>
                        onCategoryChanged(isSelected ? null : category),
                  ),
                );
              }),
              ...customCategories.map((cat) {
                final isSelected = customCategoryFilter == cat.id;
                final color = Color(cat.colorValue);
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(
                      '${cat.icon} ${cat.name}',
                      style: TextStyle(
                        color: isSelected ? color : idleText,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: color.withAlpha(38),
                    backgroundColor: chipBg,
                    side: BorderSide(
                      color: isSelected ? color : Colors.transparent,
                    ),
                    onSelected: (_) =>
                        onCustomCategoryChanged(isSelected ? null : cat.id),
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(
                  avatar: Icon(Icons.add_rounded, size: 16, color: primary),
                  label: Text(
                    'تصنيف',
                    style: TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: primary.withAlpha(20),
                  side: BorderSide(color: primary.withAlpha(76)),
                  onPressed: onAddCustomCategory,
                ),
              ),
              ...TaskPriority.values.map((priority) {
                final isSelected = priorityFilter == priority;
                final color = TaskVisuals.priorityColor(priority);
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    avatar: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(
                      priority.label,
                      style: TextStyle(
                        color: isSelected ? color : idleText,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: color.withAlpha(38),
                    backgroundColor: chipBg,
                    showCheckmark: false,
                    side: BorderSide(
                      color: isSelected ? color : Colors.transparent,
                    ),
                    onSelected: (_) =>
                        onPriorityChanged(isSelected ? null : priority),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
