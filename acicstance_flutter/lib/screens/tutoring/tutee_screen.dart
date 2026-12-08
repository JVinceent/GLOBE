import 'package:flutter/material.dart';
import '../../content/tutoring.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_dialog.dart';
import '../home/reveal.dart';
import 'cicstem_style.dart';
import 'course_card.dart';
import 'list_parts.dart';

/// The courses a tutee can join (`assets/CICSTEM-upgrade/Ref_Tutee.png`).
/// Tutors are deliberately not listed, so no student's details are published.
/// JOIN is a stub until tutoring has a backend.
class TuteeScreen extends StatelessWidget {
  const TuteeScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return CicstemScaffold(
      background: CicstemArt.skyBackground,
      // Cards grow with the screen height so tall phones aren't left empty. A
      // sliver that fills the screen keeps the event logo at the bottom, and
      // lets everything scroll on short ones.
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The four cards share what the heading and logo (about 340) leave over.
          final cardHeight = ((constraints.maxHeight - 340) / tutoringCourses.length).clamp(90.0, 140.0);

          return CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Align(alignment: Alignment.centerLeft, child: CicstemBackButton(onPressed: onBack)),
                      const CicstemHeading(
                        title: 'TUTEE',
                        message: 'Share your materials and let’s make your learning session count',
                        art: CicstemArt.helphieTutee,
                      ),
                      for (final (i, course) in tutoringCourses.indexed) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.md),
                        Reveal(
                          delay: i * 70,
                          fromY: 16,
                          child: CourseCard(
                            course: course,
                            minHeight: cardHeight,
                            onJoin: () => showUnavailableFeature(context, 'Join ${course.label}'),
                          ),
                        ),
                      ],
                      const Spacer(),
                      const CicstemFooterLogo(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
