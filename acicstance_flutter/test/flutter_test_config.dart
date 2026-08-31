import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Auto-loaded by the Flutter test runner for every test file under this
/// directory. `google_fonts` returns a text style synchronously with a
/// system-font fallback already wired in (`fontFamilyFallback`), but kicks
/// off its real network fetch in a detached Future. There is no network
/// access in this offline test sandbox, so that fetch always fails; the
/// fallback font has already rendered correctly by the time it does.
/// `TestWidgetsFlutterBinding` routes that detached failure through the
/// `reportTestException` hook and fails the enclosing test on it — we only
/// want to stop that specific, expected failure from failing the test, so
/// it's filtered here.
///
/// Real visual-parity goldens (Phase 1+) should bundle the actual Poppins/
/// Inter TTFs as test assets so they assert against the real glyphs instead
/// of relying on this fallback — see google_fonts' own testing guide.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final previousReporter = reportTestException;
  reportTestException = (FlutterErrorDetails details, String testDescription) {
    final message = details.exceptionAsString();
    if (message.contains('google_fonts was unable to load font') ||
        message.contains('Failed to load font with url')) {
      return; // expected in the offline test sandbox — see doc comment above.
    }
    previousReporter(details, testDescription);
  };

  await testMain();
}
