import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/backend.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_request_repository.dart';
import 'package:acicstance_flutter/data/fixture_data/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'package:acicstance_flutter/screens/item_detail_screen.dart';
import 'package:acicstance_flutter/screens/school_supplies_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';

import 'helpers/test_app.dart';

/// Records what the screens send, and can be told to fail like the server.
class _RecordingRequests extends FixtureRequestRepository {
  final sent = <List<ItemRequestLine>>[];
  RequestException? failWith;

  @override
  Future<ItemReceipt> submitItems(List<ItemRequestLine> lines) async {
    sent.add(lines);
    if (failWith case final e?) throw e;
    return super.submitItems(lines);
  }
}

/// B4: the carts and Inventory's Borrow / Request send real item requests —
/// the right lines, a guest block, and a cart that survives a failure.
void main() {
  late _RecordingRequests requests;

  Repositories repos() {
    final f = Repositories.fixture();
    return Repositories(
      auth: f.auth,
      config: f.config,
      catalog: f.catalog,
      points: f.points,
      referrals: f.referrals,
      requests: requests,
      officer: f.officer,
    );
  }

  setUp(() => requests = _RecordingRequests());

  Future<void> pump(WidgetTester tester, Widget screen, {AuthStore? auth}) async {
    await tester.pumpWidget(testApp(screen, repositories: repos(), authStore: auth));
    await tester.pumpAndSettle();
  }

  testWidgets('a School Supplies cart sends each item with its quantity', (tester) async {
    await pump(tester, SchoolSuppliesScreen(onBack: () {}));

    await selectItem(tester, 'Ballpen');
    await selectItem(tester, 'Notebook');
    await tester.tap(find.text('View Items'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Increase quantity').last); // Notebook → 2
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request Items'));
    await pumpDialog(tester);
    expect(requests.sent, isEmpty);
    await tester.tap(find.text('Cancel'));
    await pumpDialog(tester);
    await tester.pump();
    expect(requests.sent, isEmpty);
    expect(find.text('Selected Items'), findsOneWidget);
    await tester.tap(find.text('Request Items'));
    await tapDialogAction(tester, 'Send request');

    expect(find.text('2 item types. Pick up your items at the CICSSC Office.'), findsOneWidget);
    expect([for (final l in requests.sent.single) '${l.qty} × ${l.name}'], ['1 × Ballpen', '2 × Notebook']);
  });

  testWidgets('when an item runs out, the cart stays open with the reason', (tester) async {
    requests.failWith = const RequestException(RequestFailure.outOfStock, 'Soap');
    await pump(tester, HygieneScreen(fromHome: false, onBack: () {}, onBackToHome: () {}));

    await selectItem(tester, 'Soap');
    await submitCart(tester, 'Request Items');

    expect(find.text('Sorry — Soap just ran out. Remove it and try again.'), findsOneWidget);
    await tapDialogAction(tester, 'Dismiss');
    await tester.pumpAndSettle();
    expect(find.text('Selected Items'), findsOneWidget, reason: 'cart screen still open');
  });

  testWidgets('guests are asked to sign in and nothing is sent', (tester) async {
    final guest = AuthStore(FixtureAuthRepository())..continueAsGuest();
    await pump(tester, HygieneScreen(fromHome: false, onBack: () {}, onBackToHome: () {}), auth: guest);

    await selectItem(tester, 'Soap');
    await submitCart(tester, 'Request Items', confirm: false);

    expect(find.text('Use your student account to send this request.'), findsOneWidget);
    expect(requests.sent, isEmpty);
  });

  testWidgets('Inventory "Borrow" sends a one-item request', (tester) async {
    final wifi = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'wifi');
    final item = wifi.items!.firstWhere((i) => i.name == 'Pocket WiFi Unit');
    await pump(tester, ItemDetailScreen(item: item, isService: false, onBack: () {}));

    await tester.tap(find.text('Borrow'));
    await tapDialogAction(tester, 'Send request');

    expect(find.text('Pick up Pocket WiFi Unit at the CICSSC Office.'), findsOneWidget);
    expect(requests.sent.single.single.qty, 1);
  });

  testWidgets('Inventory "Notify Me" does not send an item request', (tester) async {
    final wifi = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'wifi');
    final item = wifi.items!.firstWhere((i) => i.action == InventoryAction.notifyMe);
    await pump(tester, ItemDetailScreen(item: item, isService: false, onBack: () {}));

    await tester.tap(find.text('Notify Me'));
    await tapDialogAction(tester, 'Notify me');

    expect(find.text('Availability request saved'), findsOneWidget);
    expect(requests.sent, isEmpty);
  });
}
