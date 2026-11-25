import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixture_data/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/screens/category_detail_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Category Detail against acicstance-app's
/// `app/testing/references/categoryDetail.png` (itself captured from
/// INDEX.HTML's `openCategoryDetail()`). One representative category per
/// `kind` branch, since each renders a genuinely different body:
///  - `items` (wifi) — a plain item-card list, no donated tag.
///  - `items` + donated (donation) — same list shape, plus the
///    community-donated tag branch.
///  - `slots` with BOTH materials and slots sections (tutoring has only
///    slots; binding has only materials — tutoring is used here since it
///    also has a summary, exercising all three optional sections at once
///    is covered by using a slots-kind category with a slots list).
///  - `application` (contest) — summary card only, no item list at all.
///  - `links` (feedback-referral) — the plain action-row list.
void main() {
  Widget wrap(ThemeMode2 mode, String categoryId) {
    final theme = AppTheme.forMode(mode);
    final cat = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == categoryId);
    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: CategoryDetailScreen(
            category: cat,
            onBack: () {},
            onOpenItem: (_) {},
            onOpenSummary: () {},
            onOpenFeedback: () {},
          ),
        ),
      ),
    );
  }

  testWidgets('CategoryDetailScreen (items, wifi) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, 'wifi'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_items_light.png'));
  });

  testWidgets('CategoryDetailScreen (items+donated, donation) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, 'donation'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_donated_light.png'));
  });

  testWidgets('CategoryDetailScreen (slots, tutoring) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, 'tutoring'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_slots_light.png'));
  });

  testWidgets('CategoryDetailScreen (application, contest) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, 'contest'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_application_light.png'));
  });

  testWidgets('CategoryDetailScreen (links, feedback-referral) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light, 'feedback-referral'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_links_light.png'));
  });

  testWidgets('CategoryDetailScreen (items, wifi) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark, 'wifi'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(CategoryDetailScreen), matchesGoldenFile('category_detail_items_dark.png'));
  });
}
