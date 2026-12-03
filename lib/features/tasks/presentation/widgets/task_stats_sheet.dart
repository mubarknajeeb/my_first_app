import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task_enums.dart';
import '../state/task_controller.dart';
import '../utils/task_visuals.dart';

/// Detailed statistics modal showing built-in & custom category breakdown, backup trigger, and cleanup.
class TaskStatsSheet extends StatelessWidget {
  final TaskController controller;
  final VoidCallback onClearCompleted;
  final VoidCallback onOpenBackup;

  const TaskStatsSheet({
    super.key,
    required this.controller,
    required this.onClearCompleted,
    required this.onOpenBackup,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final primary = Theme.of(context).colorScheme.primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Material(
            color: bgColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withAlpha(102),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'إحصائيات الإنجاز 📊',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            onOpenBackup();
                          },
                          icon: const Icon(Icons.backup_rounded, size: 18),
                          label: const Text('نسخ احتياطي'),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'الإجمالي',
                          value: '${controller.totalCount}',
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          label: 'المكتملة',
                          value: '${controller.completedCount}',
                          color: AppColors.priorityLow,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          label: 'المتأخرة',
                          value: '${controller.overdueCount}',
                          color: AppColors.priorityHigh,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withAlpha(22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: primary.withAlpha(64)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.timer_rounded, color: primary, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'جلسات التركيز: ${controller.completedFocusSessions}',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          '${controller.totalFocusMinutes} دقيقة',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'التوزيع حسب التصنيف',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...TaskCategory.values.map((category) {
                    final total = controller.countByCategory(category);
                    final done = controller.completedByCategory(category);
                    return _CategoryProgressRow(
                      label: '${category.icon} ${category.label}',
                      done: done,
                      total: total,
                      color: TaskVisuals.categoryColor(category),
                      textColor: textColor,
                    );
                  }),
                  ...controller.customCategories.map((cat) {
                    final total = controller.countByCustomCategory(cat.id);
                    final done = controller.completedByCustomCategory(cat.id);
                    return _CategoryProgressRow(
                      label: '${cat.icon} ${cat.name}',
                      done: done,
                      total: total,
                      color: Color(cat.colorValue),
                      textColor: textColor,
                    );
                  }),
                  const SizedBox(height: 12),
                  Text(
                    'المهام المتبقية حسب الأولوية',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TaskPriority.values.map((priority) {
                      final color = TaskVisuals.priorityColor(priority);
                      final pending = controller.pendingByPriority(priority);
                      final total = controller.countByPriority(priority);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: color.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: color.withAlpha(90)),
                        ),
                        child: Text(
                          '${priority.label}: $pending متبقية (من $total)',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (controller.completedCount > 0) ...[
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          onClearCompleted();
                        },
                        icon: const Icon(
                          Icons.cleaning_services_rounded,
                          color: AppColors.priorityHigh,
                        ),
                        label: Text(
                          'مسح المهام المكتملة (${controller.completedCount})',
                          style: const TextStyle(
                            color: AppColors.priorityHigh,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: AppColors.priorityHigh.withAlpha(128),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _CategoryProgressRow extends StatelessWidget {
  final String label;
  final int done;
  final int total;
  final Color color;
  final Color textColor;

  const _CategoryProgressRow({
    required this.label,
    required this.done,
    required this.total,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$done / $total',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: color.withAlpha(38),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
