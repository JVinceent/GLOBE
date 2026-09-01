import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `.support-row` (~line 844 of INDEX.HTML) — a plain, non-interactive
/// icon + name + description row, via acicstance-app's
/// `app/screens/academicContest/SupportRow.tsx`. Deliberately has no status
/// pill, stepper, or CTA of its own (Migration.md: "no quantity, no cart,
/// no tracking") — the list is purely informational, with the one available
/// action (Request Assistance) living below it as a single screen-level
/// button instead.
class SupportRow extends StatelessWidget {
  const SupportRow({super.key, required this.item, this.isLast = false});

  final SupportItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: isLast ? null : BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: SizedBox(width: 22, height: 22, child: Center(child: supportIcon(item.icon, colors.blueLight, size: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                const SizedBox(height: 3),
                Text(
                  item.desc,
                  style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
