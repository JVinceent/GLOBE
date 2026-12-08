import 'package:flutter/material.dart';
import '../../content/tutoring.dart';
import '../../theme/app_theme.dart';
import 'cicstem_style.dart';

/// A year level that opens to show the subjects a tutor can apply for.
class YearCard extends StatelessWidget {
  const YearCard({
    super.key,
    required this.year,
    required this.open,
    required this.onToggle,
    required this.onApply,
    required this.headerHeight,
  });

  final TutoringYear year;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<TutoringCourse> onApply;

  /// Taller screens ask for taller year rows, which also get larger type.
  final double headerHeight;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              child: Container(
                constraints: BoxConstraints(minHeight: headerHeight),
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.md, AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(year.label, style: cicstemText(headerHeight >= 80 ? 25 : 22, color: CicstemColors.ink)),
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: duration,
                      child: const Icon(Icons.keyboard_arrow_down_rounded, size: 32, color: CicstemColors.sky),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            // Once open, bring any subjects below the fold into view.
            onEnd: () {
              if (!open) return;
              Scrollable.ensureVisible(
                context,
                duration: duration,
                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              );
            },
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.lg, AppSpacing.md),
                    child: Column(
                      children: [
                        for (final course in year.courses) _SubjectRow(course: course, onApply: () => onApply(course)),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.course, required this.onApply});

  final TutoringCourse course;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(course.label, style: cicstemText(18, color: CicstemColors.subject)),
                ),
                Text(
                  course.days.join(' | '),
                  style: cicstemText(13, color: CicstemColors.ink, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CicstemActionButton(label: 'APPLY', semanticLabel: 'Apply to tutor ${course.label}', onPressed: onApply),
        ],
      ),
    );
  }
}
