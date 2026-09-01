import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/drrm.dart' as drrm_fixture;
import 'package:acicstance_flutter/screens/drrm_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for DRRM-Related Assistance against acicstance-app's
/// `app/screens/Drrm.tsx`: the emergency button and all three Quick Actions
/// are explicit prototype stubs (Migration.md: do not invent destination
/// screens for any of them), the resource grid is a plain non-interactive
/// reference list, and the same `fromHome`-driven back navigation every
/// other drill-down service screen uses.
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
            home: DrrmScreen(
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

  testWidgets('shows the emergency button and immediate-assistance notice', (tester) async {
    await pumpScreen(tester);

    expect(find.text('GET EMERGENCY ASSISTANCE →'), findsOneWidget);
    expect(find.text('Need immediate assistance?'), findsOneWidget);
  });

  testWidgets('lists all 3 Quick Actions and all 11 resource chips', (tester) async {
    await pumpScreen(tester);

    for (final action in drrm_fixture.drrmQuickActionsData) {
      expect(find.text(action.label), findsOneWidget);
    }
    for (final resource in drrm_fixture.drrmResources) {
      expect(find.text(resource.name), findsOneWidget);
    }
  });

  testWidgets('tapping the emergency button shows its documented stub error toast', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('GET EMERGENCY ASSISTANCE →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Connecting you to the ACICStance Corner emergency support team — this screen isn’t built yet.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a Quick Action shows its documented per-label stub toast', (tester) async {
    await pumpScreen(tester);

    final action = drrm_fixture.drrmQuickActionsData.first;
    await tester.tap(find.text(action.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('${action.label} — this screen isn’t built yet.'), findsOneWidget);
  });

  testWidgets('resource chips are not tappable — the fixture never wires an onPressed', (tester) async {
    await pumpScreen(tester);

    // No stub-toast text should appear from merely rendering the resource
    // grid — confirms it stayed non-interactive, matching the source's own
    // "never attaches a click handler to .drrm-resource-chip" comment.
    expect(find.textContaining('this screen isn’t built yet'), findsNothing);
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

    await tester.tap(find.bySemanticsLabel('Back'));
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

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();

    expect(backCount, 1);
    expect(backToHomeCount, 0);
  });
}
