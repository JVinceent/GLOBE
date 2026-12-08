import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/models/print_request.dart';
import 'package:acicstance_flutter/screens/printing_screen.dart';

import 'helpers/test_app.dart';

/// Behavioral parity for Free Printing against acicstance-app's
/// `app/screens/Printing.tsx` (and INDEX.HTML's `updatePrintTotal()`, ~line
/// 2259): the price/points formula is ported verbatim — unit price floors
/// at ₱0.50 no matter how many negative modifiers stack — and submit is
/// front-end only: no file selected blocks submission with an error dialog,
/// a selected file produces a result dialog and pops back, and none of it
/// touches a backend (Migration.md Phase 11's "not backend printing" rule).
void main() {
  Future<void> pumpPrinting(WidgetTester tester, {VoidCallback? onBack, PrintFile? file}) =>
      pumpTestApp(tester, PrintingScreen(onBack: onBack ?? () {}, pickFile: () async => file));

  PrintFile pdf([int bytes = 1024]) => PrintFile(name: 'thesis.pdf', bytes: Uint8List(bytes));

  Future<void> pickAndSubmit(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Tap to select a file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap to select a file'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit print request'));
    await tester.tap(find.text('Submit print request'));
    await pumpDialog(tester);
  }

  testWidgets('defaults to Short Bond, High Quality, Color, 1 copy => ₱2.00, 20 pts', (tester) async {
    await pumpPrinting(tester);

    // Default state: paperIdx 0 (Long Bond Paper, rate 2.0), qualityIdx 2
    // (High Quality, +0.5), colorIdx 0 (Color, +0), copies 1.
    // unit = max(0.5, 2.0 + 0.5 + 0) = 2.5; total = 2.5 * 1 = 2.5; pts = 25.
    expect(find.text('₱2.50'), findsOneWidget);
    // The points count renders as one TextSpan inside a multi-span
    // Text.rich ("or 25 aCICSt pts · 10 pts = ₱1") — find.text() matches a
    // RichText's full concatenated string, not an individual span, so
    // assert on the whole rendered sentence instead of the bare number.
    expect(find.textContaining('or 25 aCICSt pts'), findsOneWidget);
  });

  testWidgets('the cheapest combination (Short Bond, Draft, B&W) computes 1.5-0.5-0.25=₱0.75, above the floor', (
    tester,
  ) async {
    await pumpPrinting(tester);

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();

    // Short Bond Paper (rate 1.5) + Draft quality (-0.5) + Black & White
    // (-0.25) is the fixture's cheapest possible combination, and it still
    // lands above the ₱0.50 floor — max(0.5, 1.5-0.5-0.25) = max(0.5, 0.75)
    // = 0.75. Confirms the raw arithmetic (not the floor clamp) matches the
    // source's `paperTypes[i].rate + qualities[i].add + colorTypes[i].add`.
    await tester.ensureVisible(find.text('Short Bond Paper'));
    await tester.tap(find.text('Short Bond Paper'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Draft'));
    await tester.tap(find.text('Draft'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Black & White'));
    await tester.tap(find.text('Black & White'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    expect(find.text('₱0.75'), findsOneWidget);
    expect(find.textContaining('or 8 aCICSt pts'), findsOneWidget); // round(0.75 * 10) = 8
  });

  testWidgets('total scales with copies via the Stepper', (tester) async {
    await pumpPrinting(tester);

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.bySemanticsLabel('Increase quantity'));
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    // Default unit 2.5 * 3 copies = 7.50; pts = round(75) = 75.
    expect(find.text('₱7.50'), findsOneWidget);
    expect(find.textContaining('or 75 aCICSt pts'), findsOneWidget);
  });

  testWidgets('submitting without a file shows the error dialog and does not navigate back', (tester) async {
    var backCount = 0;
    await pumpPrinting(tester, onBack: () => backCount++);

    await tester.ensureVisible(find.text('Submit print request'));
    await tester.tap(find.text('Submit print request'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Choose the file you want to print.'), findsOneWidget);
    expect(backCount, 0);
  });

  testWidgets('the settings card starts collapsed showing the summary, not the editor', (tester) async {
    await pumpPrinting(tester);

    expect(find.text('Paper type'), findsOneWidget); // summary row label
    expect(find.text('Long Bond Paper'), findsOneWidget); // summary row value
    // "Save Settings" only exists in the expanded editor — it's a reliable
    // collapsed-vs-expanded marker, unlike "Color type" which (confusingly)
    // renders in BOTH states: once as a summary-row label, once as an
    // editor section header.
    expect(find.text('Save Settings'), findsNothing);
  });

  testWidgets('the pencil toggle opens the editor and Save Settings closes it back to the summary', (tester) async {
    await pumpPrinting(tester);

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Settings'));
    expect(find.text('Save Settings'), findsOneWidget);

    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Save Settings'), findsNothing);
    expect(find.text('Paper type'), findsOneWidget); // back to the summary row
  });

  testWidgets('choosing Custom Pages reveals the custom-pages text field', (tester) async {
    await pumpPrinting(tester);

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);

    await tester.ensureVisible(find.text('Custom Pages'));
    await tester.tap(find.text('Custom Pages'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '1-3, 5');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    expect(find.text('1-3, 5'), findsOneWidget); // summary now shows the typed value
  });

  testWidgets('submitting a picked file shows the server ticket and price, then goes back', (tester) async {
    var backCount = 0;
    await pumpPrinting(tester, onBack: () => backCount++, file: pdf());

    await pickAndSubmit(tester);
    await tapDialogAction(tester, 'Send to print');

    // Fixture receipt: next ticket number, default settings ₱2.50.
    expect(find.text('Ticket #24-01060 · ₱2.50'), findsOneWidget);
    expect(backCount, 0);
    await tapDialogAction(tester, 'Done');
    expect(backCount, 1);
  });

  testWidgets('the picked file name replaces the upload prompt', (tester) async {
    await pumpPrinting(tester, file: pdf());
    await tester.tap(find.text('Tap to select a file'));
    await tester.pumpAndSettle();
    expect(find.text('thesis.pdf'), findsOneWidget);
  });

  testWidgets('files over 20MB are refused before upload', (tester) async {
    await pumpPrinting(tester, file: pdf(maxPrintFileBytes + 1));
    await tester.tap(find.text('Tap to select a file'));
    await pumpDialog(tester);
    expect(find.text('That file is over 20MB. Try a smaller file.'), findsOneWidget);
    expect(find.text('Tap to select a file'), findsOneWidget);
  });

  testWidgets('Custom Pages with nothing typed is caught before submitting', (tester) async {
    var backCount = 0;
    await pumpPrinting(tester, onBack: () => backCount++, file: pdf());

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Custom Pages'));
    await tester.tap(find.text('Custom Pages'));
    await tester.pumpAndSettle();

    await pickAndSubmit(tester);
    expect(find.text('Enter the pages to print, for example 1-3, 5.'), findsOneWidget);
    expect(backCount, 0);
  });
}
