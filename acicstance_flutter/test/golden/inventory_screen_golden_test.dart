import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/inventory_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Inventory against acicstance-app's
/// `app/testing/references/inventory.png` (itself captured from
/// INDEX.HTML's `#inventoryView`).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);
    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(
        theme: theme,
        child: InventoryScreen(onBack: () {}, onOpenCategory: (_) {}, onOpenItem: (_, _) {}),
      ),
    );
  }

  testWidgets('InventoryScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(InventoryScreen), matchesGoldenFile('inventory_screen_light.png'));
  });

  testWidgets('InventoryScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(InventoryScreen), matchesGoldenFile('inventory_screen_dark.png'));
  });
}
