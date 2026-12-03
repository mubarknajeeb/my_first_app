import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task_enums.dart';

/// Search input paired with a quick sort-order selector.
class TaskSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final SortType sortType;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<SortType> onSortChanged;

  const TaskSearchBar({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.sortType,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 76 : 20),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: controller,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: textColor, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'ابحث عن مهمة...',
                hintTextDirection: TextDirection.rtl,
                hintStyle: TextStyle(color: textColor.withAlpha(102)),
                prefixIcon: Icon(Icons.search_rounded, color: primary),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear_rounded,
                          color: textColor.withAlpha(128),
                        ),
                        tooltip: 'مسح البحث',
                        onPressed: onClearSearch,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: onSearchChanged,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 76 : 20),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: PopupMenuButton<SortType>(
            initialValue: sortType,
            tooltip: 'ترتيب المهام',
            icon: Icon(Icons.sort_rounded, color: primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: onSortChanged,
            itemBuilder: (context) => SortType.values.map((sort) {
              final selected = sort == sortType;
              return PopupMenuItem<SortType>(
                value: sort,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 18,
                        color: selected ? primary : textColor.withAlpha(102),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        sort.label,
                        style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
