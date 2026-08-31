import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/placeholder_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Phase 0 golden coverage: confirms the placeholder shell renders and is
/// wired to the design tokens correctly in both themes. This is NOT a
/// visual-parity check against INDEX.HTML yet (there's no feature UI to
/// compare) — it exists so the golden-test + AppThemeScope plumbing is
/// proven out before Phase 1 starts producing real per-screen goldens.
///
/// Real screen goldens (Phase 1+) belong in sibling files here, one per
/// screen, and their exported PNGs are what testing/scripts/compare.mjs
/// diffs against acicstance-app's existing HTML-vs-app references. Those
/// goldens will need the actual Poppins/Inter TTFs available to the test
/// font loader so glyph shapes match acicstance-app's goldens.
///
/// Run this suite with `flutter test --no-test-assets` (see google_fonts'
/// own example test) so it can't see any bundled font asset and falls back
/// to the platform font instead of trying to validate/fetch a real Google
/// Font — this Phase 0 smoke test only proves the AppThemeScope plumbing,
/// not font shapes.
void main() {
  Widget wrap(ThemeMode2 mode, Widget child) {
    final theme = AppTheme.forMode(mode);
    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(theme: theme, child: child),
    );
  }

  testWidgets('PlaceholderScreen renders in light mode', (tester) async {
    await tester.pumpWidget(
      wrap(ThemeMode2.light, const PlaceholderScreen(title: 'Home', phase: 'Phase 4', showBack: false)),
    );
    await expectLater(
      find.byType(PlaceholderScreen),
      matchesGoldenFile('placeholder_screen_light.png'),
    );
  });

  testWidgets('PlaceholderScreen renders in dark mode', (tester) async {
    await tester.pumpWidget(
      wrap(ThemeMode2.dark, const PlaceholderScreen(title: 'Home', phase: 'Phase 4', showBack: false)),
    );
    await expectLater(
      find.byType(PlaceholderScreen),
      matchesGoldenFile('placeholder_screen_dark.png'),
    );
  });
}
