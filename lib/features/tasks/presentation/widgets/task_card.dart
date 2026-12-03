import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';
import '../../domain/task_enums.dart';
import '../utils/task_visuals.dart';

/// Dismissible Material 3 task card supporting subtasks, pinning, recurrence, reminders, and focus mode.
class TaskCard extends StatefulWidget {
  final Task task;
  final CustomCategory? customCategory;
  final bool compact;
  final Future<bool> Function()? confirmDismiss;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTogglePin;
  final VoidCallback onOpenFocusTimer;
  final VoidCallback? onDuplicate;
  final VoidCallback? onRescheduleTomorrow;
  final ValueChanged<String> onToggleSubtask;

  const TaskCard({
    super.key,
    required this.task,
    this.customCategory,
    this.compact = false,
    this.confirmDismiss,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onTogglePin,
    required this.onOpenFocusTimer,
    this.onDuplicate,
    this.onRescheduleTomorrow,
    required this.onToggleSubtask,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _subtasksExpanded = false;

  void _showQuickActions(BuildContext context, Color primary) {
    final task = widget.task;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : Colors.white;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Material(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(102),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                      child: Row(
                        children: [
                          Icon(Icons.flash_on_rounded, color: primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.edit_note_rounded, color: primary),
                      title: const Text('تعديل المهمة'),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        widget.onEdit();
                      },
                    ),
                    if (widget.onDuplicate != null)
                      ListTile(
                        leading: Icon(Icons.copy_rounded, color: primary),
                        title: const Text('نسخ كـ مهمة جديدة'),
                        onTap: () {
                          Navigator.pop(sheetCtx);
                          widget.onDuplicate!();
                        },
                      ),
                    if (widget.onRescheduleTomorrow != null && !task.isDone)
                      ListTile(
                        leading: Icon(
                          Icons.next_plan_outlined,
                          color: AppColors.priorityMedium,
                        ),
                        title: const Text('تأجيل الموعد إلى الغد'),
                        onTap: () {
                          Navigator.pop(sheetCtx);
                          widget.onRescheduleTomorrow!();
                        },
                      ),
                    ListTile(
                      leading: Icon(
                        task.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        color: primary,
                      ),
                      title: Text(
                        task.isPinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى',
                      ),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        widget.onTogglePin();
                      },
                    ),
                    if (!task.isDone)
                      ListTile(
                        leading: Icon(Icons.timer_outlined, color: primary),
                        title: const Text('بدء مؤقت التركيز'),
                        onTap: () {
                          Navigator.pop(sheetCtx);
                          widget.onOpenFocusTimer();
                        },
                      ),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.priorityHigh,
                      ),
                      title: const Text(
                        'حذف المهمة',
                        style: TextStyle(color: AppColors.priorityHigh),
                      ),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        widget.onDelete();
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;

    final dueLabel = TaskVisuals.formatDueDateLabel(task);
    final dueColor = TaskVisuals.dueDateColor(task, primary);
    final overdue = task.isOverdue();

    final catLabel = widget.customCategory != null
        ? '${widget.customCategory!.icon} ${widget.customCategory!.name}'
        : '${task.category.icon} ${task.category.label}';
    final catColor = widget.customCategory != null
        ? Color(widget.customCategory!.colorValue)
        : TaskVisuals.categoryColor(task.category);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: widget.compact ? 3 : 5,
      ),
      child: Dismissible(
        key: Key(task.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: widget.confirmDismiss != null
            ? (_) => widget.confirmDismiss!()
            : null,
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 20),
          decoration: BoxDecoration(
            color: AppColors.priorityHigh.withAlpha(216),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
              SizedBox(height: 4),
              Text('حذف', style: TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        onDismissed: (_) => widget.onDelete(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: BorderDirectional(
              start: BorderSide(
                color: TaskVisuals.priorityColor(task.priority),
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 64 : 18),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onEdit,
            onLongPress: () => _showQuickActions(context, primary),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: widget.compact ? 8 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: _TaskCheckbox(
                          key: Key('task_checkbox_${task.id}'),
                          isDone: task.isDone,
                          primary: primary,
                          title: task.title,
                          onTap: widget.onToggle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (task.isPinned) ...[
                                  Icon(
                                    Icons.push_pin_rounded,
                                    size: 15,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: task.isDone
                                          ? textColor.withAlpha(102)
                                          : textColor,
                                      decoration: task.isDone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      decorationColor:
                                          textColor.withAlpha(102),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!widget.compact && task.note.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                task.note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textColor.withAlpha(140),
                                ),
                              ),
                            ],
                            SizedBox(height: widget.compact ? 5 : 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _TaskBadge(label: catLabel, color: catColor),
                                _TaskBadge(
                                  label: task.priority.label,
                                  color: TaskVisuals.priorityColor(
                                      task.priority),
                                ),
                                if (dueLabel.isNotEmpty)
                                  _TaskBadge(
                                    label: overdue
                                        ? '⚠️ متأخرة ($dueLabel)'
                                        : '📅 $dueLabel',
                                    color: dueColor,
                                  ),
                                if (task.hasReminder && task.dueDate != null)
                                  _TaskBadge(label: '🔔 تذكير', color: primary),
                                if (task.recurrence != RecurrenceType.none)
                                  _TaskBadge(
                                    label: '🔁 ${task.recurrence.label}',
                                    color: AppColors.categoryWork,
                                  ),
                                if (task.subtasks.isNotEmpty)
                                  InkWell(
                                    onTap: () => setState(
                                      () =>
                                          _subtasksExpanded = !_subtasksExpanded,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    child: _TaskBadge(
                                      label:
                                          '☑️ ${task.completedSubtasksCount}/${task.subtasks.length}',
                                      color: primary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!task.isDone)
                                IconButton(
                                  icon: Icon(
                                    Icons.timer_outlined,
                                    color: primary.withAlpha(204),
                                    size: 20,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 34,
                                    minHeight: 34,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: widget.onOpenFocusTimer,
                                  tooltip: 'مؤقت التركيز',
                                ),
                              IconButton(
                                icon: Icon(
                                  task.isPinned
                                      ? Icons.push_pin_rounded
                                      : Icons.push_pin_outlined,
                                  color: task.isPinned
                                      ? primary
                                      : textColor.withAlpha(115),
                                  size: 19,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: widget.onTogglePin,
                                tooltip: task.isPinned ? 'إلغاء التثبيت' : 'تثبيت',
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.edit_note_rounded,
                                  color: primary.withAlpha(178),
                                  size: 22,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: widget.onEdit,
                                tooltip: 'تعديل',
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.priorityHigh.withAlpha(178),
                                  size: 20,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: widget.onDelete,
                                tooltip: 'حذف',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (task.subtasks.isNotEmpty && _subtasksExpanded) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: task.subtasksProgress,
                        minHeight: 5,
                        backgroundColor: primary.withAlpha(30),
                        valueColor: AlwaysStoppedAnimation<Color>(primary),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...task.subtasks.map(
                      (sub) => InkWell(
                        onTap: () => widget.onToggleSubtask(sub.id),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                sub.isDone
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                size: 18,
                                color: sub.isDone
                                    ? primary
                                    : textColor.withAlpha(128),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  sub.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: sub.isDone
                                        ? textColor.withAlpha(102)
                                        : textColor.withAlpha(216),
                                    decoration: sub.isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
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
    );
  }
}

class _TaskCheckbox extends StatelessWidget {
  final bool isDone;
  final Color primary;
  final String title;
  final VoidCallback onTap;

  const _TaskCheckbox({
    super.key,
    required this.isDone,
    required this.primary,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: isDone,
      label: isDone ? 'إلغاء إتمام $title' : 'إتمام $title',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? primary : Colors.transparent,
            border: Border.all(
              color: isDone ? primary : Colors.grey.shade400,
              width: 2,
            ),
          ),
          child: isDone
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
              : null,
        ),
      ),
    );
  }
}

class _TaskBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _TaskBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(38),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(102), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
