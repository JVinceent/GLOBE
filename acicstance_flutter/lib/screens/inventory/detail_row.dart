import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.event-detail-list`/`.event-detail-row` (~line 476 of INDEX.HTML)
/// — the key/value rows on Item Detail (Status, Quantity / Slots, Current
/// queue, Next availability), via acicstance-app's `app/screens/
/// inventory/DetailRow.tsx`. Shared verbatim by the source with Event
/// Detail (Phase 15, not yet migrated) — built locally here rather than
/// promoted to `lib/widgets/`, the same "reuse cross-folder once a later
/// phase actually needs it" approach as `Reveal`.
class DetailList extends StatelessWidget {
  const DetailList({super.key, required this.rows});

  final List<(String label, String value)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, row) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: i < rows.length - 1
                  ? BoxDecoration(border: Border(bottom: BorderSide(color: theme.colors.border)))
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row.$1, style: AppFont.interRegular(fontSize: AppFontSize.base, color: theme.colors.textSecondary)),
                  const SizedBox(width: 12),
                  // Flexible + right-align — the source's two-Text row has
                  // no explicit wrap handling either, but a long value (e.g.
                  // Item Detail opened from a Category Detail Summary Card,
                  // whose `sub` can be a full sentence rather than a short
                  // "4 of 6"-style answer) needs to wrap rather than
                  // overflow the row.
                  Flexible(
                    child: Text(
                      row.$2,
                      textAlign: TextAlign.right,
                      style: AppFont.interBold(fontSize: AppFontSize.base, color: theme.colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
