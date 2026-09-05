import 'package:flutter/material.dart';
import '../../models/my_requests.dart';
import '../../theme/app_theme.dart';
import '../../widgets/back_button.dart';
import '../../widgets/screen.dart';
import '../inventory/detail_row.dart';

/// My Requests -> In Progress -> "View": a clean key/value detail list
/// (Ticket Number, Service, Date, and the service-specific detail line —
/// e.g. "Soft cover · 120 pages"), reusing the same [DetailList] pattern
/// as Inventory's Item Detail screen rather than repeating the list
/// card's own layout. Deliberately does NOT show the Uploaded/Queued/
/// Printing/Ready stepper — that progress is already visible on the list
/// card itself, so repeating it here would be redundant.
class InProgressDetailScreen extends StatelessWidget {
  const InProgressDetailScreen({super.key, required this.item, required this.onBack});

  final InProgressItem item;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    final rows = <(String, String)>[
      ('Ticket Number', item.id),
      ('Service', item.serviceName),
      ('Date', item.date),
      ('Details', item.detailLine),
      ('Queue Position', '${item.aheadCount} people ahead of you'),
    ];

    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to In Progress'),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.serviceName,
                    style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DetailList(rows: rows),
              ],
            ),
          ),
        ],
      ),
    );
  }
}