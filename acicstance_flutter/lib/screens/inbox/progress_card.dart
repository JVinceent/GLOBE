import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../theme/app_theme.dart';

/// Ports `.progress-card` (~line 1130) — a segmented status track plus a
/// stage dot/label row underneath it, both driven by the same per-stage
/// `state` (done/active/pending), via acicstance-app's
/// `app/screens/inbox/ProgressCard.tsx`.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.waitLabel, required this.stages});

  final String waitLabel;
  final List<QueueStage> stages;

  Color _stageColor(QueueStageState state, ThemeColors colors) {
    switch (state) {
      case QueueStageState.done:
        return colors.success;
      case QueueStageState.active:
        return colors.blueLight;
      case QueueStageState.pending:
        return colors.border;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      margin: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'STATUS',
                  style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
                      .copyWith(letterSpacing: AppLetterSpacing.wider),
                ),
                Text(waitLabel, style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                for (var i = 0; i < stages.length; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Expanded(
                    child: Container(
                      height: 9,
                      decoration: BoxDecoration(
                        color: _stageColor(stages[i].state, colors),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final stage in stages)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 17,
                        height: 17,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (stage.state == QueueStageState.active)
                              Container(
                                width: 17,
                                height: 17,
                                decoration: BoxDecoration(
                                  color: colors.blueLight.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(color: _stageColor(stage.state, colors), shape: BoxShape.circle),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stage.label,
                        textAlign: TextAlign.center,
                        style: (stage.state != QueueStageState.pending
                                ? AppFont.interBold(fontSize: 9.5, color: colors.textSecondary)
                                : AppFont.interSemiBold(fontSize: 9.5, color: colors.textTertiary)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
