import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/events_list_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for All Events against acicstance-app's captured
/// reference for `#eventsListView` (itself sourced from INDEX.HTML).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(
        theme: theme,
        child: EventsListScreen(onBack: () {}, onOpenEvent: (_) {}),
      ),
    );
  }

  testWidgets('EventsListScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(EventsListScreen), matchesGoldenFile('events_list_light.png'));
  });

  testWidgets('EventsListScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(EventsListScreen), matchesGoldenFile('events_list_dark.png'));
  });
}
