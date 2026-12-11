import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// "N people ahead of you" summary shown above the queue stepper: a large,
/// bold count next to its label on a soft blue panel.
class QueueAheadCard extends StatelessWidget {
  const QueueAheadCard({super.key, required this.aheadCount});

  final int aheadCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: colors.blueLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$aheadCount',
            style: AppFont.poppinsExtraBold(fontSize: 40, color: colors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text(
            aheadCount == 1 ? 'person ahead of you' : 'people ahead of you',
            style: AppFont.interBold(fontSize: AppFontSize.lg, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
