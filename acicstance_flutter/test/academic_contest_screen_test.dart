import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/academic_contest.dart' as acs_fixture;
import 'package:acicstance_flutter/screens/academic_contest_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Academic Contest Support against acicstance-app's
/// `app/screens/AcademicContest.tsx`: a static, non-stateful support list
/// (no quantity, no cart, no "added" concept anywhere on this screen —
/// Migration.md is explicit this must not become another inventory
/// workflow), ONE request action that always fires the same success toast
/// regardless of which items exist, and the same `fromHome`-driven back
/// navigation every other drill-down service screen uses.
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
            home: AcademicContestScreen(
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

  testWidgets('lists every acsItems entry with its name and description', (tester) async {
    await pumpScreen(tester);

    for (final item in acs_fixture.acsItems) {
      // findsWidgets, not findsOneWidget: the last item's name,
      // "Competitor Promotion & Recognition", is also the promo callout's
      // own title below the list — the same string legitimately rendering
      // twice, same pattern as Phase 10's "Academic Contest Support"
      // category-header/summary-title overlap.
      expect(find.text(item.name), findsWidgets);
      expect(find.text(item.desc), findsOneWidget);
    }
  });

  testWidgets('no item row has a quantity stepper, Add button, or status pill', (tester) async {
    await pumpScreen(tester);

    // The list is purely informational — none of Phase 12/13's
    // item-selection affordances exist here.
    expect(find.text('Add Item'), findsNothing);
    expect(find.text('✓ Added'), findsNothing);
    expect(find.textContaining('available'), findsNothing);
  });

  testWidgets('shows the Competitor Promotion & Recognition promo callout', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Competitor Promotion & Recognition'), findsWidgets); // list row + promo title share this string
    expect(
      find.text(
        'Help us support and promote CICS competitors through announcements, social media features, and recognition materials.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping Request Assistance shows the fixed success toast', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Request Assistance →'));
    await tester.tap(find.text('Request Assistance →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Assistance request sent — the CICS Student Council will follow up.'), findsOneWidget);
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
