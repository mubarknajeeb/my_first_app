import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../state/task_controller.dart';

/// Modal sheet for exporting and importing full task & category backups as JSON.
class BackupSheet extends StatefulWidget {
  final TaskController controller;

  const BackupSheet({super.key, required this.controller});

  @override
  State<BackupSheet> createState() => _BackupSheetState();
}

class _BackupSheetState extends State<BackupSheet> {
  final TextEditingController _importController = TextEditingController();
  bool _replaceExisting = false;
  String? _feedbackMessage;
  bool _feedbackSuccess = true;

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  Future<void> _copyExport() async {
    final jsonText = widget.controller.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!mounted) return;
    setState(() {
      _feedbackSuccess = true;
      _feedbackMessage =
          'تم نسخ النسخة الاحتياطية (${widget.controller.totalCount} مهمة) إلى الحافظة';
    });
  }

  Future<void> _copyTextSummary() async {
    final summary = widget.controller.exportReadableSummary();
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    setState(() {
      _feedbackSuccess = true;
      _feedbackMessage = 'تم نسخ الملخص النصي للمهام إلى الحافظة';
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    if (!mounted) return;
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      setState(() {
        _feedbackSuccess = false;
        _feedbackMessage = 'الحافظة فارغة حالياً';
      });
      return;
    }
    _importController.text = text;
  }

  void _runImport() {
    final raw = _importController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _feedbackSuccess = false;
        _feedbackMessage = 'ألصق نص النسخة الاحتياطية JSON أولاً';
      });
      return;
    }
    final result = widget.controller.importBackupJson(
      raw,
      replaceExisting: _replaceExisting,
    );
    setState(() {
      _feedbackSuccess = result.ok;
      _feedbackMessage = result.message;
    });
  }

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
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
                top: 16,
                left: 24,
                right: 24,
              ),
              child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 16),
                  Text(
                    'النسخ الاحتياطي والاستعادة 💾',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _copyExport,
                      icon: const Icon(Icons.copy_all_rounded),
                      label: Text(
                        'نسخ نسخة احتياطية (${widget.controller.totalCount} مهمة)',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _copyTextSummary,
                      icon: const Icon(Icons.summarize_outlined),
                      label: const Text('نسخ ملخص نصي للمهام'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'استيراد من JSON',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _pasteFromClipboard,
                        icon: const Icon(Icons.content_paste_rounded, size: 16),
                        label: const Text('لصق من الحافظة'),
                      ),
                    ],
                  ),
                  TextField(
                    controller: _importController,
                    maxLines: 4,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: textColor, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '{"tasks": [...]}',
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withAlpha(18)
                          : Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'استبدال المهام الحالية بالكامل',
                      style: TextStyle(color: textColor, fontSize: 14),
                    ),
                    subtitle: Text(
                      'عند الإيقاف سيتم دمج المهام الجديدة مع الحالية',
                      style: TextStyle(
                        color: textColor.withAlpha(140),
                        fontSize: 12,
                      ),
                    ),
                    value: _replaceExisting,
                    onChanged: (v) => setState(() => _replaceExisting = v),
                  ),
                  if (_feedbackMessage != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_feedbackSuccess
                                ? AppColors.priorityLow
                                : AppColors.priorityHigh)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _feedbackMessage!,
                        style: TextStyle(
                          color: _feedbackSuccess
                              ? AppColors.priorityLow
                              : AppColors.priorityHigh,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _runImport,
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('استيراد الآن'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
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
