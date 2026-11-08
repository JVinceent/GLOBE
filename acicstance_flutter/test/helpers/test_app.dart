import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/backend.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/notifications_store.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Shared harness for screen tests: provides the fixture repositories and
/// every app-wide store that
/// `main.dart` provides (so screens that read one don't throw
/// ProviderNotFoundException), wraps the WHOLE MaterialApp in
/// [AppThemeScope] like main.dart does, and optionally mounts [AppToast].
///
/// Add new app-wide providers HERE, once, rather than in individual tests.
/// New repositories need no change here — they come from
/// [Repositories.providers].
Widget testApp(
  Widget home, {
  ThemeMode2 mode = ThemeMode2.light,
  bool withToast = true,
  ToastStore? toastStore,
  AuthStore? authStore,
  NotificationsStore? notificationsStore,
  Repositories? repositories,
}) {
  final theme = AppTheme.forMode(mode);
  final repos = repositories ?? Repositories.fixture();
  return MultiProvider(
    providers: [
      ...repos.providers,
      ChangeNotifierProvider<ToastStore>(create: (_) => toastStore ?? ToastStore()),
      ChangeNotifierProvider<AuthStore>(create: (_) => authStore ?? AuthStore(repos.auth)),
      ChangeNotifierProvider<NotificationsStore>(create: (_) => notificationsStore ?? NotificationsStore()),
    ],
    child: AppThemeScope(
      theme: theme,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.toThemeData(),
        builder: withToast ? (context, child) => Stack(children: [?child, const AppToast()]) : null,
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
  bool withToast = true,
}) async {
  await tester.pumpWidget(testApp(home, mode: mode, withToast: withToast));
  await tester.pumpAndSettle();
}

/// Advances partway into AppToast's enter tween so its text is findable.
/// Never use pumpAndSettle for this — it runs past the toast's lifetime.
Future<void> pumpToast(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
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
Future<void> submitCart(WidgetTester tester, String submitLabel) async {
  await tester.tap(find.text('View Items'));
  await tester.pumpAndSettle();
  expect(find.text('Selected Items'), findsOneWidget);
  await tester.tap(find.text(submitLabel));
  await pumpToast(tester);
}
