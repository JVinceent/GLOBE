import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Hygiene Essentials Granting against
/// acicstance-app's `app/screens/Hygiene.tsx`: a single flat item list (no
/// Granting/Borrowing tabs, unlike School Supplies), the shared
/// resource-request add/remove/quantity rules, the `fromHome`-driven back
/// target (Home vs. Inventory), and the "Back to Inventory" label staying
/// static regardless of `fromHome` — preserved exactly as the source does.
void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    bool fromHome = false,
    VoidCallback? onBack,
    VoidCallback? onBackToHome,
  }) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: (context, child) => Stack(children: [?child, const AppToast()]),
            home: HygieneScreen(
              fromHome: fromHome,
              onBack: onBack ?? () {},
              onBackToHome: onBackToHome ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists every hgItems entry with its name', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Sanitary Napkins'), findsOneWidget);
    expect(find.text('Soap'), findsOneWidget);
    expect(find.text('Alcohol / Sanitizer'), findsOneWidget);
    expect(find.text('Tissue / Wet Wipes'), findsOneWidget);
    expect(find.text('Face Masks'), findsOneWidget);
    expect(find.text('Toothbrush & Toothpaste'), findsOneWidget);
  });

  testWidgets('out-of-stock items (Alcohol/Sanitizer, Face Masks) show Unavailable', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Out of stock'), findsNWidgets(2));
    expect(find.text('Unavailable'), findsNWidgets(2));
  });

  testWidgets('adding an item shows it Added and in the Selected Items cart', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    expect(find.text('✓ Added'), findsOneWidget);
    expect(find.text('Sanitary Napkins'), findsNWidgets(2));
  });

  testWidgets('Continue shows the item-type toast and clears the cart', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Request →'));
    await tester.tap(find.text('Continue to Request →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Request sent for 1 item type — pick up at the CICS help desk.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('No items selected yet'), findsOneWidget);
  });

  testWidgets('fromHome:true routes the back button to onBackToHome, not onBack', (tester) async {
    var backCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromHome: true,
      onBack: () => backCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back to Inventory'));
    await tester.pump();

    expect(backToHomeCount, 1);
    expect(backCount, 0);
  });

  testWidgets('fromHome:false routes the back button to onBack, not onBackToHome', (tester) async {
    var backCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromHome: false,
      onBack: () => backCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back to Inventory'));
    await tester.pump();

    expect(backCount, 1);
    expect(backToHomeCount, 0);
  });
}
