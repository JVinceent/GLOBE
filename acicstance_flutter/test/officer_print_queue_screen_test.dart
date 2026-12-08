import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/officer_print_queue_screen.dart';

import 'helpers/test_app.dart';

/// The officer's print desk (B3) over the fixture queue: one job printing
/// (#24-01047), one queued (#24-01059).
void main() {
  testWidgets('groups open jobs by stage with student and file details', (tester) async {
    await pumpTestApp(tester, OfficerPrintQueueScreen(onBack: () {}));

    expect(find.text('PRINTING (1)'), findsOneWidget);
    expect(find.text('IN QUEUE (1)'), findsOneWidget);
    expect(find.text('#24-01059'), findsOneWidget);
    expect(find.text('Juan Dela Cruz · 21-00000 · TXN-0516'), findsOneWidget);
    expect(find.text('Thesis_Chapter_3.pdf'), findsOneWidget);
    expect(find.text('Start printing'), findsOneWidget);
    expect(find.text('Mark ready for pickup'), findsOneWidget);
  });

  testWidgets('moving a job along updates the queue live; completing removes it', (tester) async {
    await pumpTestApp(tester, OfficerPrintQueueScreen(onBack: () {}));

    await tester.ensureVisible(find.text('Start printing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start printing'));
    await tapDialogAction(tester, 'Start printing');
    expect(find.text('Now printing #24-01059.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('PRINTING (2)'), findsOneWidget);
    expect(find.text('IN QUEUE (1)'), findsNothing);

    await tester.ensureVisible(find.text('Mark ready for pickup').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark ready for pickup').first);
    await tapDialogAction(tester, 'Mark ready');
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('READY FOR PICKUP (1)'), findsOneWidget);

    await tester.ensureVisible(find.text('Picked up — complete'));
    await tester.tap(find.text('Picked up — complete'));
    await tapDialogAction(tester, 'Complete ticket');
    expect(find.text('#24-01047 completed — points awarded.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('#24-01047'), findsNothing);
  });

  testWidgets('Open asks for a file link and opens it', (tester) async {
    Uri? opened;
    await pumpTestApp(
      tester,
      OfficerPrintQueueScreen(
        onBack: () {},
        openUrl: (url) async {
          opened = url;
          return true;
        },
      ),
    );

    await tester.ensureVisible(find.text('Thesis_Chapter_3.pdf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thesis_Chapter_3.pdf'));
    await tester.pumpAndSettle();
    expect(opened?.path, endsWith('Thesis_Chapter_3.pdf'));
  });
}
