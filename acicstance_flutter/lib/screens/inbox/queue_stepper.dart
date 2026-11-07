import 'package:flutter/material.dart';

import '../../models/queue.dart';
import '../../theme/app_theme.dart';

/// The circle+connector-line stepper (Uploaded→Queued→Printing→Ready):
/// each stage occupies an equal-width cell containing [line-left, circle,
/// line-right] so that adjoining cells' half-segments meet exactly at the
/// cell boundary, forming one continuous connector between circle centers
/// regardless of label width.
///
/// Shared by [ActiveRequestCard] (the single Active Request at the top of
/// the Activity screen) and the My Requests -> In Progress screen (each of
/// which needs its own independent stepper for its own request).
class QueueStepper extends StatelessWidget {
  const QueueStepper({super.key, required this.stages});

  final List<QueueStage> stages;

  static const circleSize = 15.0;

  Color _lineColor(ThemeColors colors, int segmentIndex) {
    if (segmentIndex < 0 || segmentIndex >= stages.length) {
      return Colors.transparent;
    }
    return stages[segmentIndex].state == QueueStageState.done
        ? colors.blueLight
        : colors.border;
  }

  Widget _circle(ThemeColors colors, QueueStageState state) {
    switch (state) {
      case QueueStageState.done:
        return Container(
          width: circleSize,
          height: circleSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.blueLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 16, color: Colors.white),
        );
      case QueueStageState.active:
        return Container(
          width: circleSize,
          height: circleSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.blueLight,
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      case QueueStageState.pending:
        return Container(
          width: circleSize,
          height: circleSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface2,
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colors.border,
              shape: BoxShape.circle,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Row(
      children: [
        for (var i = 0; i < stages.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0
                            ? Colors.transparent
                            : _lineColor(colors, i - 1),
                      ),
                    ),
                    _circle(colors, stages[i].state),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == stages.length - 1
                            ? Colors.transparent
                            : _lineColor(colors, i),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  stages[i].label,
                  textAlign: TextAlign.center,
                  style: stages[i].state != QueueStageState.pending
                      ? AppFont.interBold(
                          fontSize: 11,
                          color: colors.textSecondary,
                        )
                      : AppFont.interSemiBold(
                          fontSize: 11,
                          color: colors.textTertiary,
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
