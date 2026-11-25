import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/widgets/load_builder.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('shows LoadingView until the future completes, then the builder', (tester) async {
    final completer = Completer<String>();
    await tester.pumpWidget(testApp(
      Scaffold(body: LoadBuilder<String>(load: () => completer.future, builder: (_, v) => Text('value: $v'))),
      withToast: false,
    ));

    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.textContaining('value:'), findsNothing);

    completer.complete('ok');
    await tester.pump();

    expect(find.byType(LoadingView), findsNothing);
    expect(find.text('value: ok'), findsOneWidget);
  });

  testWidgets('shows ErrorView on failure, and Try again re-runs the load', (tester) async {
    var calls = 0;
    Future<String> load() async {
      calls++;
      if (calls == 1) throw StateError('network down');
      return 'recovered';
    }

    await tester.pumpWidget(testApp(
      Scaffold(body: LoadBuilder<String>(load: load, builder: (_, v) => Text(v))),
      withToast: false,
    ));
    await tester.pump();

    // Load errors are reported, not swallowed.
    expect(tester.takeException(), isA<StateError>());
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Couldn’t load this right now.'), findsOneWidget);
    // The raw error is for logs, not students.
    expect(find.textContaining('network down'), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('recovered'), findsOneWidget);
  });

  testWidgets('does not reload when the parent rebuilds', (tester) async {
    var calls = 0;
    Future<int> load() async => ++calls;
    final rebuild = ValueNotifier(0);

    await tester.pumpWidget(testApp(
      Scaffold(
        body: ValueListenableBuilder<int>(
          valueListenable: rebuild,
          builder: (_, n, _) => LoadBuilder<int>(load: load, builder: (_, v) => Text('loaded $v / rebuild $n')),
        ),
      ),
      withToast: false,
    ));
    await tester.pump();
    rebuild.value++;
    await tester.pump();

    expect(calls, 1);
    expect(find.text('loaded 1 / rebuild 1'), findsOneWidget);
  });

  testWidgets('reloadOn re-runs the load quietly, keeping content on screen', (tester) async {
    var calls = 0;
    final signal = StreamController<void>();
    final pending = Completer<int>();
    Future<int> load() {
      calls++;
      return calls == 1 ? Future.value(1) : pending.future;
    }

    await tester.pumpWidget(testApp(
      Scaffold(body: LoadBuilder<int>(load: load, reloadOn: signal.stream, builder: (_, v) => Text('v$v'))),
      withToast: false,
    ));
    await tester.pump();
    expect(find.text('v1'), findsOneWidget);

    signal.add(null);
    await tester.pump();
    // Reloading: old content stays, no spinner.
    expect(find.text('v1'), findsOneWidget);
    expect(find.byType(LoadingView), findsNothing);

    pending.complete(2);
    await tester.pump(); // future resolves → setState
    await tester.pump(); // rebuild
    expect(find.text('v2'), findsOneWidget);
    await signal.close();
  });
}
