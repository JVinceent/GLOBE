import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports the same filter-chip look Inventory root's own All/Available/Not
/// Available row uses — extracted so Category Detail's per-item filter can
/// use the identical chip instead of a second copy.
class InvFilterChip extends StatelessWidget {
  const InvFilterChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? colors.blueLight : colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text(
          label,
          style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: selected ? Colors.white : colors.textSecondary),
        ),
      ),
    );
  }
}