import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/backend.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/notifications_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_dialog.dart';
import 'package:acicstance_flutter/widgets/tab_header.dart';

/// Shared harness for screen tests: provides the fixture repositories and
/// the app-wide stores from `main.dart`, and wraps MaterialApp in [AppThemeScope].
///
/// Add new app-wide providers HERE, once, rather than in individual tests.
/// New repositories need no change here — they come from
/// [Repositories.providers].
Widget testApp(
  Widget home, {
  ThemeMode2 mode = ThemeMode2.light,
  AuthStore? authStore,
  NotificationsStore? notificationsStore,
  Repositories? repositories,
}) {
  final theme = AppTheme.forMode(mode);
  final repos = repositories ?? Repositories.fixture();
  return MultiProvider(
    providers: [
      ...repos.providers,
      ChangeNotifierProvider<AuthStore>(create: (_) => authStore ?? AuthStore(repos.auth)),
      ChangeNotifierProvider<NotificationsStore>(create: (_) => notificationsStore ?? NotificationsStore()),
    ],
    child: AppThemeScope(
      theme: theme,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.toThemeData(),
        home: home,
      ),
    ),
  );
}

/// Pumps [testApp] and settles entry animations.
Future<void> pumpTestApp(
  WidgetTester tester,
  Widget home, {
  ThemeMode2 mode = ThemeMode2.light,
}) async {
  await tester.pumpWidget(testApp(home, mode: mode));
  await tester.pumpAndSettle();
}

/// Decodes the tab header logo before capturing a golden.
Future<void> precacheTabHeaderLogo(WidgetTester tester) async {
  final logo = find.descendant(of: find.byType(TabHeader), matching: find.byType(Image));
  await tester.runAsync(() => precacheImage(tester.widget<Image>(logo).image, tester.element(logo)));
}

/// Advances the dialog transition even when the screen behind it is animating.
Future<void> pumpDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

Future<void> tapDialogAction(WidgetTester tester, String label) async {
  await pumpDialog(tester);
  await tester.tap(find.descendant(
    of: find.byType(AppDialog),
    matching: find.widgetWithText(FilledButton, label),
  ));
  await pumpDialog(tester);
  await pumpDialog(tester);
}

/// The "Select item" checkbox on the resource-list row showing [itemName]
/// (School Supplies, Hygiene, Reviewer Hub). The nearest [Row] above the
/// item's name is that item's row.
Finder checkboxFor(String itemName) => find.descendant(
      of: find.ancestor(of: find.text(itemName), matching: find.byType(Row)).first,
      matching: find.bySemanticsLabel('Select item'),
    );

/// Ticks [itemName]'s checkbox and settles.
Future<void> selectItem(WidgetTester tester, String itemName) async {
  await tester.ensureVisible(find.text(itemName));
  await tester.pumpAndSettle();
  await tester.tap(checkboxFor(itemName));
  await tester.pumpAndSettle();
}

/// Opens the cart via the bottom "View Items" bar and taps [submitLabel].
Future<void> submitCart(WidgetTester tester, String submitLabel, {bool confirm = true}) async {
  await tester.tap(find.text('View Items'));
  await tester.pumpAndSettle();
  expect(find.text('Selected Items'), findsOneWidget);
  await tester.tap(find.text(submitLabel));
  if (confirm) {
    await tapDialogAction(tester, 'Send request');
  } else {
    await pumpDialog(tester);
  }
}
