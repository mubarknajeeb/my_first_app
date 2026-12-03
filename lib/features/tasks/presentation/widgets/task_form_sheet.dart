import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';
import '../../domain/task_enums.dart';
import '../utils/task_visuals.dart';

/// Quick preset template for one-tap task creation inside [TaskFormSheet].
class _TaskTemplate {
  final String label;
  final String title;
  final TaskCategory category;
  final TaskPriority priority;
  final RecurrenceType recurrence;
  final List<String> subtasks;

  const _TaskTemplate({
    required this.label,
    required this.title,
    required this.category,
    required this.priority,
    this.recurrence = RecurrenceType.none,
    this.subtasks = const [],
  });
}

/// Modal bottom sheet for creating or editing v2 tasks (subtasks, recurrence, pin, reminder).
class TaskFormSheet extends StatefulWidget {
  final Task? existingTask;
  final List<CustomCategory> customCategories;
  final Future<CustomCategory?> Function() onCreateCustomCategory;
  final ValueChanged<Task> onSave;
  final VoidCallback? onDuplicate;

  const TaskFormSheet({
    super.key,
    this.existingTask,
    this.customCategories = const [],
    required this.onCreateCustomCategory,
    required this.onSave,
    this.onDuplicate,
  });

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  final TextEditingController _subtaskController = TextEditingController();

  late TaskCategory _selectedCategory;
  String? _selectedCustomCategoryId;
  late List<CustomCategory> _localCustomCategories;
  late TaskPriority _selectedPriority;
  DateTime? _selectedDueDate;
  late List<SubTask> _subtasks;
  late RecurrenceType _recurrence;
  late bool _isPinned;
  late bool _hasReminder;
  String? _titleError;

  static const List<_TaskTemplate> _templates = [
    _TaskTemplate(
      label: '💼 اجتماع عمل',
      title: 'اجتماع الفريق الأسبوعي',
      category: TaskCategory.work,
      priority: TaskPriority.high,
      recurrence: RecurrenceType.weekly,
      subtasks: ['تحضير جدول الأعمال', 'إرسال ملخص الاجتماع'],
    ),
    _TaskTemplate(
      label: '📚 جلسة مذاكرة',
      title: 'مذاكرة ومراجعة الدرس',
      category: TaskCategory.study,
      priority: TaskPriority.medium,
      subtasks: ['قراءة النقاط الرئيسية', 'حل التمارين'],
    ),
    _TaskTemplate(
      label: '🏃 تمرين رياضي',
      title: 'ممارسة الرياضة 30 دقيقة',
      category: TaskCategory.personal,
      priority: TaskPriority.low,
      recurrence: RecurrenceType.daily,
    ),
    _TaskTemplate(
      label: '🛒 تسوق',
      title: 'شراء مستلزمات المنزل',
      category: TaskCategory.personal,
      priority: TaskPriority.medium,
      subtasks: ['مراجعة النواقص', 'الدفع والفاتورة'],
    ),
  ];

  bool get _isEditing => widget.existingTask != null;

  void _applyTemplate(_TaskTemplate template) {
    final now = DateTime.now();
    setState(() {
      _titleController.text = template.title;
      _titleError = null;
      _selectedCategory = template.category;
      _selectedCustomCategoryId = null;
      _selectedPriority = template.priority;
      _recurrence = template.recurrence;
      _subtasks = template.subtasks
          .asMap()
          .entries
          .map(
            (e) => SubTask(
              id: 'sub_${now.microsecondsSinceEpoch}_${e.key}',
              title: e.value,
            ),
          )
          .toList();
    });
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedCategory = existing?.category ?? TaskCategory.personal;
    _selectedCustomCategoryId = existing?.customCategoryId;
    _localCustomCategories = List<CustomCategory>.from(widget.customCategories);
    _selectedPriority = existing?.priority ?? TaskPriority.medium;
    _selectedDueDate = existing?.dueDate;
    _subtasks = List<SubTask>.from(existing?.subtasks ?? const []);
    _recurrence = existing?.recurrence ?? RecurrenceType.none;
    _isPinned = existing?.isPinned ?? false;
    _hasReminder = existing?.hasReminder ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final initial = _selectedDueDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      final prev = _selectedDueDate;
      setState(() {
        _selectedDueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          prev?.hour ?? 0,
          prev?.minute ?? 0,
        );
      });
    }
  }

  Future<void> _pickReminderTime() async {
    final base = _selectedDueDate ?? DateTime.now();
    final initialTime = (base.hour != 0 || base.minute != 0)
        ? TimeOfDay(hour: base.hour, minute: base.minute)
        : const TimeOfDay(hour: 9, minute: 0);

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDueDate = DateTime(
          base.year,
          base.month,
          base.day,
          picked.hour,
          picked.minute,
        );
        _hasReminder = true;
      });
    }
  }

  void _addSubtask() {
    final title = _subtaskController.text.trim();
    if (title.isEmpty) return;
    setState(() {
      _subtasks.add(
        SubTask(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
          title: title,
        ),
      );
      _subtaskController.clear();
    });
  }

  Future<void> _handleAddCustomCategory() async {
    final created = await widget.onCreateCustomCategory();
    if (created != null && mounted) {
      setState(() {
        _localCustomCategories.add(created);
        _selectedCustomCategoryId = created.id;
      });
    }
  }

  void _save() {
    final cleanTitle = _titleController.text.trim();
    if (cleanTitle.isEmpty) {
      setState(() => _titleError = 'الرجاء إدخال اسم المهمة');
      return;
    }

    final cleanNote = _noteController.text.trim();
    final effectiveReminder = _hasReminder && _selectedDueDate != null;

    final task = widget.existingTask?.copyWith(
          title: cleanTitle,
          note: cleanNote,
          category: _selectedCategory,
          customCategoryId: _selectedCustomCategoryId,
          clearCustomCategoryId: _selectedCustomCategoryId == null,
          priority: _selectedPriority,
          dueDate: _selectedDueDate,
          clearDueDate: _selectedDueDate == null,
          subtasks: _subtasks,
          recurrence: _recurrence,
          isPinned: _isPinned,
          hasReminder: effectiveReminder,
        ) ??
        Task(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: cleanTitle,
          note: cleanNote,
          category: _selectedCategory,
          customCategoryId: _selectedCustomCategoryId,
          priority: _selectedPriority,
          createdAt: DateTime.now(),
          dueDate: _selectedDueDate,
          subtasks: _subtasks,
          recurrence: _recurrence,
          isPinned: _isPinned,
          hasReminder: effectiveReminder,
        );

    widget.onSave(task);
    Navigator.pop(context);
  }

  String _formatDateText(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    final dayLabel = diff == 0
        ? 'اليوم'
        : (diff == 1
            ? 'غداً'
            : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}');
    if (date.hour != 0 || date.minute != 0) {
      return '$dayLabel · ${TaskVisuals.formatTime(date)}';
    }
    return dayLabel;
  }

  void _selectQuickDate(DateTime day) {
    final prev = _selectedDueDate;
    setState(() {
      _selectedDueDate = DateTime(
        day.year,
        day.month,
        day.day,
        prev?.hour ?? 0,
        prev?.minute ?? 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final primary = Theme.of(context).colorScheme.primary;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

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
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
                top: 14,
                left: 20,
                right: 20,
              ),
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
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isEditing ? 'تعديل المهمة ✏️' : 'مهمة جديدة ✨',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isEditing && widget.onDuplicate != null)
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onDuplicate!();
                              },
                              icon: Icon(Icons.copy_rounded, color: primary),
                              tooltip: 'نسخ المهمة',
                            ),
                          FilterChip(
                            avatar: Icon(
                              _isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 16,
                              color: _isPinned ? Colors.white : primary,
                            ),
                            label: Text(
                              _isPinned ? 'مثبتة' : 'تثبيت',
                              style: TextStyle(
                                color: _isPinned ? Colors.white : textColor,
                                fontSize: 12,
                              ),
                            ),
                            selected: _isPinned,
                            selectedColor: primary,
                            showCheckmark: false,
                            onSelected: (v) => setState(() => _isPinned = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (!_isEditing) ...[
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _templates
                            .map(
                              (t) => Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(end: 8),
                                child: ActionChip(
                                  label: Text(
                                    t.label,
                                    style: TextStyle(
                                      color: primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor: primary.withAlpha(20),
                                  side: BorderSide(
                                    color: primary.withAlpha(64),
                                  ),
                                  onPressed: () => _applyTemplate(t),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleController,
                    textDirection: TextDirection.rtl,
                    autofocus: true,
                    style: TextStyle(color: textColor),
                    onChanged: (_) {
                      if (_titleError != null) {
                        setState(() => _titleError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'اسم المهمة',
                      labelStyle: TextStyle(color: textColor.withAlpha(153)),
                      hintText: 'أدخل وصف المهمة...',
                      hintTextDirection: TextDirection.rtl,
                      hintStyle: TextStyle(color: textColor.withAlpha(76)),
                      errorText: _titleError,
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withAlpha(18)
                          : Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: primary, width: 2),
                      ),
                      prefixIcon: Icon(Icons.task_alt_rounded, color: primary),
                    ),
                    onSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    textDirection: TextDirection.rtl,
                    maxLines: 2,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'ملاحظات إضافية (اختياري)',
                      labelStyle: TextStyle(color: textColor.withAlpha(153)),
                      hintText: 'تفاصيل أو خطوات سريعة...',
                      hintTextDirection: TextDirection.rtl,
                      hintStyle: TextStyle(color: textColor.withAlpha(76)),
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withAlpha(18)
                          : Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: primary, width: 2),
                      ),
                      prefixIcon: Icon(Icons.notes_rounded,
                          color: primary.withAlpha(204)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'التصنيف',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          fontSize: 15,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _handleAddCustomCategory,
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('تصنيف جديد',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...TaskCategory.values.map((cat) {
                        final isSelected = _selectedCustomCategoryId == null &&
                            _selectedCategory == cat;
                        final color = TaskVisuals.categoryColor(cat);
                        return ChoiceChip(
                          label: Text(
                            '${cat.icon} ${cat.label}',
                            style: TextStyle(
                              color: isSelected
                                  ? color
                                  : textColor.withAlpha(178),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: color.withAlpha(46),
                          side: BorderSide(
                            color: isSelected ? color : Colors.transparent,
                            width: 1.5,
                          ),
                          onSelected: (_) => setState(() {
                            _selectedCategory = cat;
                            _selectedCustomCategoryId = null;
                          }),
                        );
                      }),
                      ..._localCustomCategories.map((cat) {
                        final isSelected = _selectedCustomCategoryId == cat.id;
                        final color = Color(cat.colorValue);
                        return ChoiceChip(
                          label: Text(
                            '${cat.icon} ${cat.name}',
                            style: TextStyle(
                              color: isSelected
                                  ? color
                                  : textColor.withAlpha(178),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: color.withAlpha(46),
                          side: BorderSide(
                            color: isSelected ? color : Colors.transparent,
                            width: 1.5,
                          ),
                          onSelected: (_) => setState(
                            () => _selectedCustomCategoryId = cat.id,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'الأولوية',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: TaskPriority.values.map((priority) {
                      final isSelected = _selectedPriority == priority;
                      final color = TaskVisuals.priorityColor(priority);
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedPriority = priority),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsetsDirectional.only(end: 8),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withAlpha(46)
                                  : (isDark
                                      ? Colors.white.withAlpha(13)
                                      : Colors.grey.shade50),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? color : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  priority.label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? color
                                        : textColor.withAlpha(153),
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'موعد الاستحقاق والتذكير',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          fontSize: 15,
                        ),
                      ),
                      if (_selectedDueDate != null)
                        TextButton.icon(
                          onPressed: () => setState(() {
                            _selectedDueDate = null;
                            _hasReminder = false;
                          }),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: Text(
                            'إزالة (${_formatDateText(_selectedDueDate!)})',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _DueQuickChip(
                        label: 'اليوم',
                        selected: _selectedDueDate != null &&
                            _selectedDueDate!.year == today.year &&
                            _selectedDueDate!.month == today.month &&
                            _selectedDueDate!.day == today.day,
                        primary: primary,
                        onTap: () => _selectQuickDate(today),
                      ),
                      _DueQuickChip(
                        label: 'غداً',
                        selected: _selectedDueDate != null &&
                            _selectedDueDate!.year == tomorrow.year &&
                            _selectedDueDate!.month == tomorrow.month &&
                            _selectedDueDate!.day == tomorrow.day,
                        primary: primary,
                        onTap: () => _selectQuickDate(tomorrow),
                      ),
                      _DueQuickChip(
                        label: 'بعد أسبوع',
                        selected: _selectedDueDate != null &&
                            _selectedDueDate!.year == nextWeek.year &&
                            _selectedDueDate!.month == nextWeek.month &&
                            _selectedDueDate!.day == nextWeek.day,
                        primary: primary,
                        onTap: () => _selectQuickDate(nextWeek),
                      ),
                      ActionChip(
                        avatar: Icon(Icons.calendar_month_rounded,
                            size: 16, color: primary),
                        label: const Text('تاريخ'),
                        onPressed: _pickCustomDate,
                      ),
                      ActionChip(
                        avatar: Icon(Icons.access_time_rounded,
                            size: 16, color: primary),
                        label: Text(
                          (_selectedDueDate != null &&
                                  (_selectedDueDate!.hour != 0 ||
                                      _selectedDueDate!.minute != 0))
                              ? TaskVisuals.formatTime(_selectedDueDate!)
                              : 'وقت التذكير',
                        ),
                        onPressed: _pickReminderTime,
                      ),
                    ],
                  ),
                  if (_selectedDueDate != null)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'تفعيل إشعار تذكير',
                        style: TextStyle(color: textColor, fontSize: 14),
                      ),
                      value: _hasReminder,
                      onChanged: (v) => setState(() => _hasReminder = v),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    'التكرار التلقائي',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RecurrenceType.values.map((rec) {
                      final selected = _recurrence == rec;
                      return ChoiceChip(
                        label: Text(
                          rec.label,
                          style: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        selected: selected,
                        selectedColor: primary,
                        onSelected: (_) => setState(() => _recurrence = rec),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'الخطوات الفرعية (${_subtasks.length})',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subtaskController,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'إضافة خطوة فرعية...',
                            hintTextDirection: TextDirection.rtl,
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withAlpha(18)
                                : Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          onSubmitted: (_) => _addSubtask(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _addSubtask,
                        style: IconButton.styleFrom(backgroundColor: primary),
                        icon: const Icon(Icons.add_rounded, color: Colors.white),
                        tooltip: 'إضافة خطوة',
                      ),
                    ],
                  ),
                  if (_subtasks.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...List.generate(_subtasks.length, (idx) {
                      final sub = _subtasks[idx];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Checkbox(
                          value: sub.isDone,
                          onChanged: (v) {
                            setState(() {
                              _subtasks[idx] = sub.copyWith(isDone: v ?? false);
                            });
                          },
                        ),
                        title: Text(
                          sub.title,
                          style: TextStyle(
                            color: textColor,
                            decoration: sub.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () =>
                              setState(() => _subtasks.removeAt(idx)),
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: Icon(
                        _isEditing
                            ? Icons.save_rounded
                            : Icons.add_circle_rounded,
                        size: 22,
                      ),
                      label: Text(
                        _isEditing ? 'حفظ التعديلات' : 'إضافة المهمة',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: primary.withAlpha(102),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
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

class _DueQuickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color primary;
  final VoidCallback onTap;

  const _DueQuickChip({
    required this.label,
    required this.selected,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
      selected: selected,
      selectedColor: primary,
      onSelected: (_) => onTap(),
    );
  }
}
