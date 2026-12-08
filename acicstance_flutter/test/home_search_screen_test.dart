import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/screens/home_search_screen.dart';
import 'helpers/test_app.dart';

void main() {
  Future<void> pumpSearch(
    WidgetTester tester, {
    VoidCallback? onBack,
    ValueChanged<Service>? onOpenService,
    void Function(InventoryCategory, InventoryItem)? onOpenItem,
    ValueChanged<EventItem>? onOpenEvent,
  }) =>
      pumpTestApp(
        tester,
        HomeSearchScreen(
          onBack: onBack ?? () {},
          onOpenService: onOpenService ?? (_) {},
          onOpenItem: onOpenItem ?? (_, _) {},
          onOpenEvent: onOpenEvent ?? (_) {},
        ),
        withToast: false,
      );

  testWidgets('searching napkin finds Sanitary Napkins and opens item detail', (tester) async {
    InventoryItem? opened;
    await pumpSearch(tester, onOpenItem: (_, item) => opened = item);

    await tester.enterText(find.byType(TextField), 'napkin');
    await tester.pumpAndSettle();

    expect(find.text('Sanitary Napkins'), findsWidgets);
    await tester.tap(find.text('Sanitary Napkins').first);
    expect(opened?.name, 'Sanitary Napkins');
  });

  testWidgets('searching calculator finds Scientific Calculator', (tester) async {
    InventoryItem? opened;
    await pumpSearch(tester, onOpenItem: (_, item) => opened = item);

    await tester.enterText(find.byType(TextField), 'calculator');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scientific Calculator'));
    expect(opened?.name, 'Scientific Calculator');
  });

  testWidgets('searching class suspension finds the event and calls onOpenEvent', (tester) async {
    EventItem? opened;
    await pumpSearch(tester, onOpenEvent: (event) => opened = event);

    await tester.enterText(find.byType(TextField), 'class suspension');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Class Suspension'));
    expect(opened?.id, 'class-suspension');
  });

  testWidgets('tapping a suggestion chip fills the search field and filters results', (tester) async {
    Service? opened;
    await pumpSearch(tester, onOpenService: (s) => opened = s);

    await tester.tap(find.text('Free Printing'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Free Printing').last);
    expect(opened?.id, 'printing');
  });

  testWidgets('unmatched search shows empty state', (tester) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();

    expect(find.text('No results found'), findsOneWidget);
  });
}
