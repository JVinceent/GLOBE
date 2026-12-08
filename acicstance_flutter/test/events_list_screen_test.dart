import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture_data/events.dart' as events_fixture;
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/screens/events_list_screen.dart';
import 'helpers/test_app.dart';

/// Behavioral parity for All Events against acicstance-app's
/// `app/screens/EventsList.tsx`: every event from the shared `events`
/// fixture (the same one Home's carousel reads) renders in the full-width
/// list, tapping a card calls back with that exact event, and the Back
/// button always calls the "go to Home" callback (single entry point).
void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    VoidCallback? onBack,
    ValueChanged<EventItem>? onOpenEvent,
    DateTime Function()? now,
  }) =>
      pumpTestApp(
        tester,
        EventsListScreen(
          onBack: onBack ?? () {},
          onOpenEvent: onOpenEvent ?? (_) {},
          now: now ?? DateTime.now,
        ),
        withToast: false,
      );

  testWidgets('lists every event by name and badge', (tester) async {
    await pumpScreen(tester);

    for (final event in events_fixture.events) {
      expect(find.text(event.name), findsOneWidget);
      expect(find.text(event.badge.toUpperCase()), findsOneWidget);
    }
  });

  testWidgets('tapping an event card calls onOpenEvent with that exact event', (tester) async {
    EventItem? opened;
    await pumpScreen(tester, onOpenEvent: (event) => opened = event);

    final target = events_fixture.events.first;
    await tester.tap(find.text(target.name));
    await tester.pump();

    expect(opened?.id, target.id);
  });

  testWidgets('tapping the Back button calls onBack', (tester) async {
    var backCount = 0;
    await pumpScreen(tester, onBack: () => backCount++);

    await tester.tap(find.bySemanticsLabel('Back to Home'));
    await tester.pump();

    expect(backCount, 1);
  });

  testWidgets('filter chips switch between Announcements, Events, and Past', (tester) async {
    await pumpScreen(tester, now: () => DateTime(2026, 8, 18));

    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Class Suspension'), findsOneWidget);
    expect(find.text('Opening of LIMA Campus'), findsNothing);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Class Suspension'), findsNothing);
    expect(find.text('Opening of LIMA Campus'), findsOneWidget);

    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('Opening of LIMA Campus'), findsOneWidget);
    expect(find.text('Class Suspension'), findsNothing);
  });
}
