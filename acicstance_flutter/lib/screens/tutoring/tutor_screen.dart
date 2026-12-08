import 'package:flutter/material.dart';
import '../../content/tutoring.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_dialog.dart';
import '../home/reveal.dart';
import 'cicstem_style.dart';
import 'list_parts.dart';
import 'year_card.dart';

/// Subjects a tutor can apply for, grouped by year level
/// (`assets/CICSTEM-upgrade/Ref_Tutor.png`). One year is open at a time.
/// APPLY is a stub until tutoring has a backend.
class TutorScreen extends StatefulWidget {
  const TutorScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  TutoringYear? _open;

  @override
  Widget build(BuildContext context) {
    return CicstemScaffold(
      background: CicstemArt.skyBackground,
      // Not SliverFillRemaining: that sizes from the content's final height and
      // overflows while a year is still animating closed.
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Year rows grow on tall phones so the closed list isn't left empty.
          final rowHeight = ((constraints.maxHeight - 340) / 5).clamp(56.0, 104.0);

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        Align(alignment: Alignment.centerLeft, child: CicstemBackButton(onPressed: widget.onBack)),
                        const CicstemHeading(
                          title: 'TUTOR',
                          message: 'Get ready to guide, teach, and support your tutees effectively.',
                          art: CicstemArt.helphieTutor,
                        ),
                        for (final (i, year) in tutoringYears.indexed) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          Reveal(
                            delay: i * 70,
                            fromY: 16,
                            child: YearCard(
                              year: year,
                              open: _open == year,
                              headerHeight: rowHeight,
                              onToggle: () => setState(() => _open = _open == year ? null : year),
                              onApply: (course) => showUnavailableFeature(context, 'Apply to tutor ${course.label}'),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const CicstemFooterLogo(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
