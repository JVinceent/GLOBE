import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_pill.dart';

/// Ports `itemCardHtml()`/`.inv-item-card` (~line 3315 of INDEX.HTML) — one
/// row per item, material, or slot inside Category Detail's `items`/`slots`
/// sections, via acicstance-app's `app/screens/inventory/ItemCard.tsx`. The
/// "next line" below the status/CTA foot row prioritizes [InventoryItem.next]
/// over [InventoryItem.queue] exactly like the source's ternary — Item
/// Detail (this same phase) shows both independently instead.
class InvItemCard extends StatelessWidget {
  const InvItemCard({super.key, required this.item, required this.onPressed});

  final InventoryItem item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final nextLine = item.next != null ? 'Next available: ${item.next}' : item.queue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  item.name,
                  style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                ),
              ),
              if (item.sub != null)
                // CSS margin-collapsing note: the source's `.inv-item-sub{margin-bottom:9px}`
                // and `.inv-item-foot{margin-top:10px}` collapse to a single 10px gap in a
                // normal block flow; Flutter never collapses margins, so this uses the
                // resolved 10px directly instead of stacking 9+10.
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    item.sub!,
                    style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                  ),
                )
              else
                const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusPill(data: item.status),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.action.label,
                        style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight),
                      ),
                      const SizedBox(width: 3),
                      Icon(Icons.chevron_right, size: 14, color: colors.blueLight),
                    ],
                  ),
                ],
              ),
              if (nextLine != null) ...[
                SizedBox(height: AppSpacing.sm),
                Text(
                  nextLine,
                  style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
