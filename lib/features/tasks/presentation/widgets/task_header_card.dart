import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Gradient header card displaying task completion progress and status counters.
class TaskHeaderCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final int inProgressCount;
  final int overdueCount;
  final int focusSessionsCount;
  final double progress;
  final VoidCallback onOpenStats;

  const TaskHeaderCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.inProgressCount,
    required this.overdueCount,
    this.focusSessionsCount = 0,
    required this.progress,
    required this.onOpenStats,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final endColor = AppColors.resolveHeaderEnd(primary.toARGB32(), isDark);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [primary, endColor],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      width: 30,
                      height: 30,
                      errorBuilder: (context, error, stackTrace) =>
                          const Text('📋', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'مدير المهام',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المهام المكتملة',
                        style: TextStyle(
                          color: Colors.white.withAlpha(204),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$completedCount / $totalCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _HeaderPill(
                            label: 'قيد الإنجاز: $inProgressCount',
                            color: Colors.white.withAlpha(46),
                          ),
                          if (overdueCount > 0)
                            _HeaderPill(
                              label: 'متأخرة: $overdueCount',
                              color: AppColors.priorityHigh.withAlpha(204),
                            ),
                          if (focusSessionsCount > 0)
                            _HeaderPill(
                              label: '⏱️ تركيز: $focusSessionsCount',
                              color: Colors.white.withAlpha(46),
                            ),
                        ],
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: onOpenStats,
                    borderRadius: BorderRadius.circular(40),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 7,
                            backgroundColor: Colors.white.withAlpha(76),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                  builder: (context, val, child) => LinearProgressIndicator(
                    value: val,
                    minHeight: 9,
                    backgroundColor: Colors.white.withAlpha(76),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  final String label;
  final Color color;

  const _HeaderPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
