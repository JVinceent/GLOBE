import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/screens/item_detail_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Item Detail against acicstance-app's
/// `app/screens/ItemDetail.tsx`: the detail-list rows only render for
/// fields that are actually present, the unavailable-note banner only
/// shows for `unavailable`-status items (with the copy matching whether
/// the category is a service or physical stock), and every action still
/// only shows a prototype toast — `invPerformAction()`'s message map,
/// preserved verbatim (Migration.md's critical distinction: no real
/// transaction, queue, reservation, or notification actually happens).
void main() {
  Future<void> pumpItem(
    WidgetTester tester, {
    required String categoryId,
    required String itemName,
    bool isService = false,
  }) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    final category = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == categoryId);
    // Mirrors the router's own lookup (app_router.dart's itemDetail route):
    // items/materials/slots first, falling back to a summary-synthesized
    // item when itemName matches summary.title (e.g. "Printing Slots",
    // which has no items/materials/slots list of its own at all).
    final fromLists = [
      ...?category.items,
      ...?category.materials,
      ...?category.slots,
    ].where((i) => i.name == itemName);
    final summary = category.summary;
    final item = fromLists.isNotEmpty
        ? fromLists.first
        : (summary != null && summary.title == itemName
            ? InventoryItem(name: summary.title, sub: summary.sub, status: summary.status, action: summary.action, info: summary.info)
            : throw StateError('No item "$itemName" found in category "$categoryId"'));

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: (context, child) => Stack(children: [?child, const AppToast()]),
            home: ItemDetailScreen(item: item, isService: isService, onBack: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an out-of-stock item shows Status, Quantity, and Next availability rows', (tester) async {
    // Globe 5G Connectivity Voucher: unavailable, has sub + next, no queue.
    await pumpItem(tester, categoryId: 'wifi', itemName: 'Globe 5G Connectivity Voucher');

    expect(find.text('Status'), findsOneWidget);
    expect(find.text('OUT OF STOCK'), findsWidgets); // pill + detail-list value both render it
    expect(find.text('Quantity / Slots'), findsOneWidget);
    expect(find.text('Available: 0 of 10'), findsOneWidget);
    expect(find.text('Next availability'), findsOneWidget);
    expect(find.text('Aug 28'), findsOneWidget);
    expect(find.text('Current queue'), findsNothing);
  });

  testWidgets('a queued item (tutoring, Database Systems) shows the Current queue row', (tester) async {
    await pumpItem(tester, categoryId: 'tutoring', itemName: 'Database Systems', isService: true);

    expect(find.text('Current queue'), findsOneWidget);
    expect(find.text('6 students waiting'), findsOneWidget);
  });

  testWidgets('unavailable physical-stock item shows the non-service unavailable note', (tester) async {
    await pumpItem(tester, categoryId: 'wifi', itemName: 'Globe 5G Connectivity Voucher', isService: false);

    expect(
      find.text(
        'Currently unavailable. You can check back later — availability will be updated when items are returned or new stock becomes available.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('unavailable service item shows the service unavailable note instead', (tester) async {
    await pumpItem(tester, categoryId: 'tutoring', itemName: 'Database Systems', isService: true);

    expect(
      find.text('No slots available right now. You can check back later or view the next available schedule.'),
      findsOneWidget,
    );
  });

  testWidgets('available item shows no unavailable note at all', (tester) async {
    await pumpItem(tester, categoryId: 'wifi', itemName: 'Pocket WiFi Unit');

    expect(find.textContaining('unavailable'), findsNothing);
  });

  testWidgets('tapping the action button (Borrow) shows the documented per-item message', (tester) async {
    await pumpItem(tester, categoryId: 'wifi', itemName: 'Pocket WiFi Unit');

    await tester.tap(find.text('Borrow'));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — see
    // inbox_screen_test.dart's doc comment for why not pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Borrow request sent for Pocket WiFi Unit — pick it up at the CICS help desk.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a fixed-copy action (Reserve Printing Slot) shows its exact fixed message', (tester) async {
    await pumpItem(tester, categoryId: 'printing', itemName: 'Printing Slots', isService: true);

    await tester.tap(find.text('Reserve Printing Slot'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Printing slot reserved — see you at 2:30 PM.'), findsOneWidget);
  });

  testWidgets('tapping Access (Reviewer Hub item) shows the documented stub-access message', (tester) async {
    await pumpItem(tester, categoryId: 'reviewer', itemName: 'Programming Fundamentals Reviewer');

    await tester.tap(find.text('Access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text("Opening Programming Fundamentals Reviewer — this screen isn't built yet."),
      findsOneWidget,
    );
  });
}
