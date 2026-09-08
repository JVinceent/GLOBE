import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Category filter used by Inventory root's "Not Available" item list.
/// Replaces the old plain per-item category label (repeated above every
/// single card, even for consecutive items in the same category) with one
/// picker, so the list can be narrowed to a single category instead of
/// scrolling past every out-of-stock item across all of them.
class InvCategoryDropdown extends StatelessWidget {
  const InvCategoryDropdown({super.key, required this.categories, required this.selected, required this.onChanged});

  /// Category names to offer, in display order. "All Categories" is added
  /// automatically as the first option.
  final List<String> categories;

  /// Null means "All Categories".
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return PopupMenuButton<String?>(
      initialValue: selected,
      onSelected: onChanged,
      offset: const Offset(0, 46),
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: null,
          child: Text(
            'All Categories',
            style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
          ),
        ),
        for (final name in categories)
          PopupMenuItem<String?>(
            value: name,
            child: Text(name, style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary)),
          ),
      ],
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selected ?? 'All Categories',
                style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, size: 20, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}