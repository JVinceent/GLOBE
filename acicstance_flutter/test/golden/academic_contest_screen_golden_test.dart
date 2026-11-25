import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/academic_contest_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

import '../helpers/test_app.dart';

/// Visual-parity golden for Academic Contest Support against
/// acicstance-app's captured reference for `#academicContestView` (itself
/// sourced from INDEX.HTML).
void main() {
  Widget wrap(ThemeMode2 mode) => testApp(
    AcademicContestScreen(fromHome: false, onBack: () {}, onBackToHome: () {}),
    mode: mode,
    withToast: false,
  );

  testWidgets('AcademicContestScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(AcademicContestScreen), matchesGoldenFile('academic_contest_light.png'));
  });

  testWidgets('AcademicContestScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(AcademicContestScreen), matchesGoldenFile('academic_contest_dark.png'));
  });
}
