import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';

/// Dialog allowing users to create a custom task category with emoji and color.
class CustomCategoryDialog extends StatefulWidget {
  const CustomCategoryDialog({super.key});

  @override
  State<CustomCategoryDialog> createState() => _CustomCategoryDialogState();
}

class _CustomCategoryDialogState extends State<CustomCategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedIcon = '🚀';
  int _selectedColor = 0xFF6C5CE7;
  String? _errorText;

  static const List<String> _emojis = [
    '🚀',
    '💡',
    '🛒',
    '❤️',
    '🏋️',
    '💰',
    '🎨',
    '📌',
  ];

  static const List<int> _colors = [
    0xFF6C5CE7,
    0xFF00B894,
    0xFF0984E3,
    0xFFE17055,
    0xFFD63031,
    0xFFFD79A8,
    0xFFFDCB6E,
    0xFF636E72,
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'أدخل اسم التصنيف');
      return;
    }
    Navigator.pop(
      context,
      CustomCategory(
        id: 'cat_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        icon: _selectedIcon,
        colorValue: _selectedColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final primary = Theme.of(context).colorScheme.primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تصنيف جديد 🏷️'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                textDirection: TextDirection.rtl,
                autofocus: true,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  labelText: 'اسم التصنيف',
                  hintText: 'مثال: تسوق، صحة، مشروع...',
                  hintTextDirection: TextDirection.rtl,
                  errorText: _errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              Text(
                'الأيقونة',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emojis.map((emoji) {
                  final selected = emoji == _selectedIcon;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = emoji),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? primary.withAlpha(46)
                            : Colors.grey.withAlpha(26),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 20)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'اللون',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _colors.map((colorVal) {
                  final selected = colorVal == _selectedColor;
                  final color = Color(colorVal);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = colorVal),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? textColor : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check,
                              size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}
