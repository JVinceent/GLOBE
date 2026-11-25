import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixture_data/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/screens/item_detail_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Item Detail against acicstance-app's
/// `app/testing/references/itemDetail.png` (itself captured from
/// INDEX.HTML's `openItemDetail()`). Two states: an available item (no
/// unavailable-note banner) and an out-of-stock item (banner shown, using
/// the physical-stock copy — `isService: false`).
void main() {
  Widget wrap(ThemeMode2 mode, {required bool available}) {
    final theme = AppTheme.forMode(mode);
    final wifiCategory = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'wifi');
    final item = available
        ? wifiCategory.items!.firstWhere((i) => i.name == 'Pocket WiFi Unit')
        : wifiCategory.items!.firstWhere((i) => i.name == 'Globe 5G Connectivity Voucher');

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: ItemDetailScreen(item: item, isService: false, onBack: () {}),
        ),
      ),
    );
  }

  testWidgets('ItemDetailScreen (available) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, available: true));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ItemDetailScreen), matchesGoldenFile('item_detail_available_light.png'));
  });

  testWidgets('ItemDetailScreen (unavailable) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, available: false));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ItemDetailScreen), matchesGoldenFile('item_detail_unavailable_light.png'));
  });

  testWidgets('ItemDetailScreen (available) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark, available: true));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ItemDetailScreen), matchesGoldenFile('item_detail_available_dark.png'));
  });
}
