import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_pill.dart';

/// Ports `summaryCardHtml()`/`.inv-summary-card` (~line 3332 of INDEX.HTML)
/// — the single big CTA card `slots`/`application` categories show instead
/// of an item list (e.g. "Printing Slots", "Academic Contest Support"), via
/// acicstance-app's `app/screens/inventory/SummaryCard.tsx`. Tapping it
/// opens Item Detail with a synthesized item built from this summary
/// (mirrors the source's `Object.assign({name:summary.title,...},
/// summary)`) — see `category_detail_screen.dart`'s `_openSummary`.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary, required this.onPressed});

  final InventorySummary summary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onPressed,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.xl),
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
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  summary.title,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
              StatusPill(data: summary.status),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  summary.sub,
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.45),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      summary.action.label,
                      style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 15, color: colors.blueLight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
