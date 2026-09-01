import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `#drrmQuickActions`/`.qa-card` (~line 1540, 2913-2921 of
/// INDEX.HTML) — visually the same 3-column tile shape as Home's
/// `.qa-card` Quick Access grid (Phase 4), but that component is hardcoded
/// to Home's own fixed 3 items/handlers, so this is a fresh, generic
/// sibling rather than a forced reuse — same precedent as Phase 11's
/// `TileGrid` staying local instead of retrofitting Rewards' tile grid, via
/// acicstance-app's `app/screens/drrm/QuickActionGrid.tsx`. Every tap here
/// is an explicit prototype stub (`onPressed` always shows a "not built
/// yet" toast) — Migration.md: do not invent destination screens for
/// these.
class QuickActionGrid extends StatelessWidget {
  const QuickActionGrid({super.key, required this.items, required this.onPressed});

  final List<QuickActionItem> items;
  final ValueChanged<QuickActionItem> onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Row(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) SizedBox(width: AppSpacing.md),
          Expanded(
            child: GestureDetector(
              onTap: () => onPressed(item),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  boxShadow: theme.shadows.card,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    drrmIcon(item.icon, colors.blueLight, size: 22),
                    const SizedBox(height: 9),
                    Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: AppFont.poppinsBold(fontSize: AppFontSize.sm, color: colors.textPrimary).copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
