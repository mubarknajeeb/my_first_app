import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/rtl_responsive_container.dart';
import '../../../tasks/domain/task.dart';
import '../../../tasks/domain/task_enums.dart';
import '../../../tasks/presentation/state/task_controller.dart';
import '../../../tasks/presentation/widgets/backup_sheet.dart';
import '../../../tasks/presentation/widgets/custom_category_dialog.dart';
import 'about_screen.dart';
import 'contact_screen.dart';

/// Comprehensive in-app settings screen with appearance, productivity, data, About, and Contact links.
class SettingsScreen extends StatelessWidget {
  final TaskController controller;

  const SettingsScreen({super.key, required this.controller});

  static const List<int> _focusPresets = [15, 25, 45];

  void _showSnack(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addCustomCategory(BuildContext context) async {
    final created = await showDialog<CustomCategory>(
      context: context,
      builder: (_) => const CustomCategoryDialog(),
    );
    if (created != null) {
      controller.addCustomCategory(created);
      if (context.mounted) {
        _showSnack(context, 'تمت إضافة تصنيف "${created.name}"');
      }
    }
  }

  void _openBackupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BackupSheet(controller: controller),
    );
  }

  Future<void> _copyReadableSummary(BuildContext context) async {
    final summary = controller.exportReadableSummary();
    await Clipboard.setData(ClipboardData(text: summary));
    if (context.mounted) {
      _showSnack(context, 'تم نسخ ملخص المهام النصي إلى الحافظة');
    }
  }

  Future<void> _confirmResetDemoTasks(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('استعادة المهام التجريبية؟'),
          content: const Text(
            'سيتم استبدال المهام الحالية بالمهام الافتراضية الأولية.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('استعادة'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      controller.resetToSeedTasks();
      if (context.mounted) {
        _showSnack(context, 'تمت استعادة المهام الافتراضية');
      }
    }
  }

  Future<void> _confirmClearAllTasks(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف جميع المهام؟'),
          content: const Text(
            'سيتم مسح جميع المهام نهائياً. يُنصح بأخذ نسخة احتياطية قبل المتابعة.',
          ),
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
              child: const Text('حذف الكل'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      controller.clearAllTasks();
      if (context.mounted) {
        _showSnack(context, 'تم مسح جميع المهام');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final isDark = controller.isDarkMode;
        final primary =
            AppColors.resolvePrimary(controller.accentColorValue, isDark);
        final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
        final textColor = isDark ? AppColors.textDark : AppColors.textLight;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('الإعدادات'),
              centerTitle: true,
            ),
            body: RtlResponsiveContainer(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  _SettingsSection(
                    title: 'المظهر والتخصيص 🎨',
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: primary,
                        ),
                        title: Text(
                          'الوضع الليلي',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          isDark ? 'مفعّل حالياً' : 'مفعّل الوضع النهاري',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        value: isDark,
                        onChanged: (_) => controller.toggleTheme(),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'لون السمة الرئيسي',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: AppColors.accentOptions.map((option) {
                                final selected = controller.accentColorValue ==
                                    option.colorValue;
                                final swatch = Color(option.colorValue);
                                return Tooltip(
                                  message: option.label,
                                  child: InkWell(
                                    onTap: () => controller
                                        .setAccentColor(option.colorValue),
                                    borderRadius: BorderRadius.circular(24),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: selected
                                              ? textColor
                                              : Colors.transparent,
                                          width: 3,
                                        ),
                                        boxShadow: selected
                                            ? [
                                                BoxShadow(
                                                  color: swatch.withAlpha(120),
                                                  blurRadius: 8,
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: selected
                                          ? const Icon(
                                              Icons.check_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            )
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.view_agenda_outlined,
                          color: primary,
                        ),
                        title: Text(
                          'العرض المدمج للبطاقات',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'عرض عدد أكبر من المهام في الشاشة بمسافات أقل',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        value: controller.compactMode,
                        onChanged: controller.setCompactMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'المهام ومؤقت التركيز ⚡',
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.visibility_outlined,
                          color: primary,
                        ),
                        title: Text(
                          'إظهار المهام المكتملة في "الكل"',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'عند الإيقاف تختفي المكتملة إلا عند اختيار فلتر المكتملة',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        value: controller.showCompletedTasks,
                        onChanged: controller.setShowCompletedTasks,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.shield_outlined,
                          color: primary,
                        ),
                        title: Text(
                          'تأكيد قبل حذف المهمة',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'إظهار رسالة تأكيد إضافية عند حذف المهام',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        value: controller.confirmDelete,
                        onChanged: controller.setConfirmDelete,
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Icon(Icons.sort_rounded, color: primary),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'الترتيب الافتراضي',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            DropdownButton<SortType>(
                              value: controller.settings.defaultSortType,
                              underline: const SizedBox.shrink(),
                              onChanged: (val) {
                                if (val != null) {
                                  controller.setDefaultSortType(val);
                                }
                              },
                              items: SortType.values
                                  .map(
                                    (s) => DropdownMenuItem<SortType>(
                                      value: s,
                                      child: Text(s.label),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'مدة مؤقت التركيز الافتراضية',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${controller.defaultFocusMinutes} دقيقة',
                                  style: TextStyle(
                                    color: primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _focusPresets.map((mins) {
                                final selected =
                                    controller.defaultFocusMinutes == mins;
                                return ChoiceChip(
                                  label: Text(
                                    '$mins دقيقة',
                                    style: TextStyle(
                                      color: selected ? Colors.white : null,
                                      fontWeight: selected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                  ),
                                  selected: selected,
                                  selectedColor: primary,
                                  onSelected: (_) =>
                                      controller.setDefaultFocusMinutes(mins),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'التصنيفات والبيانات 💾',
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.label_outline_rounded, color: primary),
                        title: Text(
                          'التصنيفات المخصصة (${controller.customCategories.length})',
                          style: TextStyle(color: textColor),
                        ),
                        trailing: TextButton.icon(
                          onPressed: () => _addCustomCategory(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('إضافة'),
                        ),
                      ),
                      if (controller.customCategories.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.customCategories.map((cat) {
                            final catColor = Color(cat.colorValue);
                            return InputChip(
                              label: Text('${cat.icon} ${cat.name}'),
                              backgroundColor: catColor.withAlpha(28),
                              deleteIconColor: AppColors.priorityHigh,
                              onDeleted: () =>
                                  controller.deleteCustomCategory(cat.id),
                            );
                          }).toList(),
                        ),
                      const Divider(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.backup_rounded, color: primary),
                        title: Text(
                          'النسخ الاحتياطي والاستعادة (JSON)',
                          style: TextStyle(color: textColor),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _openBackupSheet(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.summarize_outlined, color: primary),
                        title: Text(
                          'نسخ ملخص نصي للمهام',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'مشاركة أو حفظ قائمة المهام بشكل مقروء',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => _copyReadableSummary(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.restore_page_outlined,
                          color: AppColors.priorityMedium,
                        ),
                        title: Text(
                          'استعادة المهام التجريبية',
                          style: TextStyle(color: textColor),
                        ),
                        onTap: () => _confirmResetDemoTasks(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.delete_forever_rounded,
                          color: AppColors.priorityHigh,
                        ),
                        title: const Text(
                          'مسح جميع المهام',
                          style: TextStyle(color: AppColors.priorityHigh),
                        ),
                        onTap: () => _confirmClearAllTasks(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'حول التطبيق والتواصل 📱',
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.info_outline_rounded, color: primary),
                        title: Text(
                          'حول التطبيق',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          '${AppInfo.appName} — الإصدار ${AppInfo.version}',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            Icon(Icons.support_agent_rounded, color: primary),
                        title: Text(
                          'تواصل معي',
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'أرسل اقتراحاً، أبلغ عن مشكلة، أو تابع حساباتي',
                          style: TextStyle(
                            color: textColor.withAlpha(140),
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ContactScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final Color cardColor;
  final Color textColor;
  final bool isDark;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.cardColor,
    required this.textColor,
    required this.isDark,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 64 : 18),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
