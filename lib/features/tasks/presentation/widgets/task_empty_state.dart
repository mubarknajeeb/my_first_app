import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Empty state view distinguishing zero tasks from filtered-out results.
class TaskEmptyState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  const TaskEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final primary = Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              hasActiveFilters ? '🔍' : '📭',
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 14),
            Text(
              hasActiveFilters ? 'لا توجد نتائج مطابقة' : 'لا توجد مهام',
              style: TextStyle(
                color: textColor.withAlpha(153),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasActiveFilters
                  ? 'جرّب تغيير كلمات البحث أو الفلاتر النشطة'
                  : 'اضغط + لإضافة مهمة جديدة',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withAlpha(102),
                fontSize: 14,
              ),
            ),
            if (hasActiveFilters) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onResetFilters,
                icon: Icon(Icons.refresh_rounded, color: primary),
                label: Text('إعادة ضبط الفلاتر', style: TextStyle(color: primary)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
