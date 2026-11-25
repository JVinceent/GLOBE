import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture_data/events.dart' as events_fixture;
import 'package:acicstance_flutter/screens/event_detail_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Event Detail against acicstance-app's captured
/// reference for `#eventDetailView` (itself sourced from INDEX.HTML).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);
    final event = events_fixture.events.first;

    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(
        theme: theme,
        child: EventDetailScreen(event: event, fromList: false, onBackToList: () {}, onBackToHome: () {}),
      ),
    );
  }

  testWidgets('EventDetailScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(EventDetailScreen), matchesGoldenFile('event_detail_light.png'));
  });

  testWidgets('EventDetailScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(EventDetailScreen), matchesGoldenFile('event_detail_dark.png'));
  });
}
