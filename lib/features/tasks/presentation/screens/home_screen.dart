import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/rtl_responsive_container.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../domain/task.dart';
import '../state/task_controller.dart';
import '../widgets/backup_sheet.dart';
import '../widgets/custom_category_dialog.dart';
import '../widgets/focus_timer_sheet.dart';
import '../widgets/task_card.dart';
import '../widgets/task_empty_state.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_form_sheet.dart';
import '../widgets/task_header_card.dart';
import '../widgets/task_search_bar.dart';
import '../widgets/task_stats_sheet.dart';

/// Main v2 task manager screen with focus timer, custom categories, backup, and recurring tasks.
class HomeScreen extends StatefulWidget {
  final TaskController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _fabAnimController;

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  Future<CustomCategory?> _createCustomCategory() async {
    final created = await showDialog<CustomCategory>(
      context: context,
      builder: (_) => const CustomCategoryDialog(),
    );
    if (created != null) {
      widget.controller.addCustomCategory(created);
    }
    return created;
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskFormSheet(
        customCategories: widget.controller.customCategories,
        onCreateCustomCategory: _createCustomCategory,
        onSave: widget.controller.addTask,
      ),
    );
  }

  void _openEditSheet(Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskFormSheet(
        existingTask: task,
        customCategories: widget.controller.customCategories,
        onCreateCustomCategory: _createCustomCategory,
        onSave: widget.controller.updateTask,
        onDuplicate: () => _handleDuplicateTask(task.id),
      ),
    );
  }

  void _openFocusTimer(Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FocusTimerSheet(
        task: task,
        initialMinutes: widget.controller.defaultFocusMinutes,
        onCompleteTask: () => _handleToggleTask(task.id),
        onFocusSessionCompleted: (minutes) {
          widget.controller.recordFocusSession(minutes);
          if (!mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          messenger.clearSnackBars();
          messenger.showSnackBar(
            SnackBar(
              content: Text('أحسنت! تم تسجيل جلسة تركيز ($minutes دقيقة) ⏱️'),
            ),
          );
        },
      ),
    );
  }

  void _openSettingsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  void _openBackupSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BackupSheet(controller: widget.controller),
    );
  }

  void _openStatsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskStatsSheet(
        controller: widget.controller,
        onClearCompleted: _handleClearCompleted,
        onOpenBackup: _openBackupSheet,
      ),
    );
  }

  void _handleToggleTask(String id) {
    final nextOccurrence = widget.controller.toggleTask(id);
    if (nextOccurrence != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'تم إتمام المهمة وإنشاء التكرار التالي (${nextOccurrence.recurrence.label})',
          ),
        ),
      );
    }
  }

  Future<bool> _confirmTaskDelete(Task task) async {
    if (!widget.controller.confirmDelete) return true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل تريد حذف مهمة "${task.title}"؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.priorityHigh,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    return confirmed == true;
  }

  Future<void> _requestDeleteTask(Task task) async {
    final allowed = await _confirmTaskDelete(task);
    if (!allowed || !mounted) return;
    _handleDeleteTask(task.id);
  }

  void _handleDuplicateTask(String id) {
    final copy = widget.controller.duplicateTask(id);
    if (copy == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text('تم نسخ "${copy.title}"')),
    );
  }

  void _handleRescheduleTomorrow(String id) {
    widget.controller.rescheduleTaskTomorrow(id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(content: Text('تم تأجيل المهمة إلى الغد 📅')),
    );
  }

  void _handleDeleteTask(String id) {
    final removed = widget.controller.deleteTask(id);
    if (removed == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('تم حذف "${removed.task.title}"'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => widget.controller.restoreTask(
            removed.task,
            index: removed.index,
          ),
        ),
      ),
    );
  }

  void _handleClearCompleted() {
    final cleared = widget.controller.clearCompleted();
    if (cleared.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('تم مسح ${cleared.length} مهام مكتملة'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => widget.controller.restoreMany(cleared),
        ),
      ),
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final controller = widget.controller;
        final isDark = controller.isDarkMode;
        final primary =
            AppColors.resolvePrimary(controller.accentColorValue, isDark);
        final bgColor = isDark ? AppColors.bgDark : AppColors.bgLight;
        final visibleTasks = controller.filteredTasks;

        return Scaffold(
          backgroundColor: bgColor,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 222,
                pinned: true,
                backgroundColor: primary,
                flexibleSpace: FlexibleSpaceBar(
                  background: TaskHeaderCard(
                    completedCount: controller.completedCount,
                    totalCount: controller.totalCount,
                    inProgressCount: controller.inProgressCount,
                    overdueCount: controller.overdueCount,
                    focusSessionsCount: controller.completedFocusSessions,
                    progress: controller.progress,
                    onOpenStats: _openStatsSheet,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: _openBackupSheet,
                    icon: const Icon(
                      Icons.backup_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    tooltip: 'النسخ الاحتياطي',
                  ),
                  IconButton(
                    onPressed: _openStatsSheet,
                    icon: const Icon(
                      Icons.analytics_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    tooltip: 'الإحصائيات',
                  ),
                  IconButton(
                    onPressed: controller.toggleTheme,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Icon(
                        isDark
                            ? Icons.wb_sunny_rounded
                            : Icons.nights_stay_rounded,
                        key: ValueKey(isDark),
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                    tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: IconButton(
                      onPressed: _openSettingsScreen,
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                      tooltip: 'الإعدادات',
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: RtlResponsiveContainer(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TaskSearchBar(
                      controller: _searchController,
                      searchQuery: controller.searchQuery,
                      sortType: controller.sortType,
                      onSearchChanged: controller.setSearchQuery,
                      onClearSearch: () {
                        _searchController.clear();
                        controller.setSearchQuery('');
                      },
                      onSortChanged: controller.setSortType,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: RtlResponsiveContainer(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TaskFilterBar(
                      statusFilter: controller.statusFilter,
                      categoryFilter: controller.categoryFilter,
                      customCategoryFilter: controller.customCategoryFilter,
                      customCategories: controller.customCategories,
                      priorityFilter: controller.priorityFilter,
                      todayOnlyFilter: controller.todayOnlyFilter,
                      todayCount: controller.todayCount,
                      hasActiveFilters: controller.hasActiveFilters,
                      onStatusChanged: controller.setStatusFilter,
                      onCategoryChanged: controller.setCategoryFilter,
                      onCustomCategoryChanged:
                          controller.setCustomCategoryFilter,
                      onPriorityChanged: controller.setPriorityFilter,
                      onToggleTodayOnly: controller.toggleTodayOnlyFilter,
                      onAddCustomCategory: _createCustomCategory,
                      onClearFilters: _clearAllFilters,
                    ),
                  ),
                ),
              ),
              if (!controller.isInitialized)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visibleTasks.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: RtlResponsiveContainer(
                    child: TaskEmptyState(
                      hasActiveFilters: controller.hasActiveFilters,
                      onResetFilters: _clearAllFilters,
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = visibleTasks[index];
                      return RtlResponsiveContainer(
                        child: TaskCard(
                          task: task,
                          customCategory: controller
                              .findCustomCategory(task.customCategoryId),
                          compact: controller.compactMode,
                          confirmDismiss: controller.confirmDelete
                              ? () => _confirmTaskDelete(task)
                              : null,
                          onToggle: () => _handleToggleTask(task.id),
                          onEdit: () => _openEditSheet(task),
                          onDelete: () => _requestDeleteTask(task),
                          onTogglePin: () => controller.togglePin(task.id),
                          onOpenFocusTimer: () => _openFocusTimer(task),
                          onDuplicate: () => _handleDuplicateTask(task.id),
                          onRescheduleTomorrow: () =>
                              _handleRescheduleTomorrow(task.id),
                          onToggleSubtask: (subId) =>
                              controller.toggleSubtask(task.id, subId),
                        ),
                      );
                    },
                    childCount: visibleTasks.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 90)),
            ],
          ),
          floatingActionButton: ScaleTransition(
            scale: _fabAnimController,
            child: FloatingActionButton.extended(
              onPressed: _openAddSheet,
              backgroundColor: primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded, size: 28),
              label: const Text(
                'مهمة جديدة',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              elevation: 6,
            ),
          ),
        );
      },
    );
  }
}
