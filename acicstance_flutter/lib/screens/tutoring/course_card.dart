import 'package:flutter/material.dart';
import '../../content/tutoring.dart';
import '../../theme/app_theme.dart';
import 'cicstem_style.dart';

/// One course in the tutee list: name, session days and a JOIN button.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course, required this.onJoin, required this.minHeight});

  final TutoringCourse course;
  final VoidCallback onJoin;

  /// Taller screens ask for taller cards, which also get larger type.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final roomy = minHeight >= 108;

    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xs, AppSpacing.xs),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(course.label, style: cicstemText(roomy ? 26 : 23, color: CicstemColors.ink)),
              ),
              Text(
                course.days.join(' | '),
                style: cicstemText(roomy ? 16 : 14, color: CicstemColors.ink, weight: FontWeight.w500),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: CicstemActionButton(
              label: 'JOIN',
              semanticLabel: 'Join ${course.label}',
              onPressed: onJoin,
              large: roomy,
            ),
          ),
        ],
      ),
    );
  }
}
