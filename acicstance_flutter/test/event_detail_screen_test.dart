import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture_data/events.dart' as events_fixture;
import 'package:acicstance_flutter/screens/event_detail_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Behavioral parity for Event Detail against acicstance-app's
/// `app/screens/EventDetail.tsx`: badge/description/Date-Time-Location
/// render for the given event, the dynamic title matches `event.name`, the
/// prototype disclaimer always shows, and — critically — `fromList` picks
/// genuinely different back-navigation targets: `true` calls
/// [EventDetailScreen.onBackToList] (closes back to the All Events list),
/// `false` calls [EventDetailScreen.onBackToHome] (closes back to Home) —
/// the INVERSE of Phase 13/14's `fromHome` polarity, per Migration.md.
void main() {
  final event = events_fixture.events.first;

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool fromList = false,
    VoidCallback? onBackToList,
    VoidCallback? onBackToHome,
  }) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      AppThemeScope(
        theme: theme,
        child: MaterialApp(
          theme: theme.toThemeData(),
          home: EventDetailScreen(
            event: event,
            fromList: fromList,
            onBackToList: onBackToList ?? () {},
            onBackToHome: onBackToHome ?? () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the event photo, name as the title, badge, description, and detail rows including source', (tester) async {
    await pumpScreen(tester);

    expect(find.byType(Image), findsOneWidget);
    expect(find.text(event.name), findsOneWidget);
    expect(find.text(event.badge.toUpperCase()), findsOneWidget);
    expect(find.text(event.desc), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text(event.date), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);
    expect(find.text(event.time), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text(event.location), findsOneWidget);
    expect(find.text('Source'), findsOneWidget);
    expect(find.text(event.source!), findsOneWidget);
    expect(find.bySemanticsLabel('Share event'), findsOneWidget);
  });

  testWidgets('shows the prototype disclaimer note', (tester) async {
    await pumpScreen(tester);

    expect(
      find.text('Event details shown are examples for this prototype — real schedules and locations come later.'),
      findsOneWidget,
    );
  });

  testWidgets('fromList:true routes the back button to onBackToList, not onBackToHome', (tester) async {
    var backToListCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromList: true,
      onBackToList: () => backToListCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();

    expect(backToListCount, 1);
    expect(backToHomeCount, 0);
  });

  testWidgets('fromList:false routes the back button to onBackToHome, not onBackToList', (tester) async {
    var backToListCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromList: false,
      onBackToList: () => backToListCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();

    expect(backToHomeCount, 1);
    expect(backToListCount, 0);
  });
}
