import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

import '../helpers/test_app.dart';

/// Visual-parity golden for Inbox against acicstance-app's
/// `app/testing/references/inbox.png` (itself captured from INDEX.HTML's
/// `#notificationsView`). Captures the settled (post entrance-tween) state.
void main() {
  Widget wrap(ThemeMode2 mode) => testApp(const InboxScreen(), mode: mode);

  testWidgets('InboxScreen matches the settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await precacheTabHeaderLogo(tester);
    // pumpAndSettle — Reveal's tweens start from inside a Future.delayed
    // callback; see home_screen_golden_test.dart's doc comment for why a
    // single fixed-duration pump doesn't settle them.
    await tester.pumpAndSettle();

    await expectLater(find.byType(InboxScreen), matchesGoldenFile('inbox_screen_light.png'));
  });

  testWidgets('InboxScreen matches the settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await precacheTabHeaderLogo(tester);
    await tester.pumpAndSettle();

    await expectLater(find.byType(InboxScreen), matchesGoldenFile('inbox_screen_dark.png'));
  });
}
