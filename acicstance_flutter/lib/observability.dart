import 'package:sentry_flutter/sentry_flutter.dart';

/// Crash/error reporting (BACKEND.md §7.5).
///
/// Enabled only when a DSN is passed at build time, e.g. in env/dev.json:
///   "SENTRY_DSN": "https://...ingest.sentry.io/...",
///   "SENTRY_ENVIRONMENT": "dev"
/// Without a DSN (tests, fixture/offline runs) [appRunner] just runs.
///
/// Privacy (lib/content/privacy_notice.dart): no names, SR Codes, emails or
/// IP addresses are attached — `sendDefaultPii` stays false and we never call
/// Sentry.configureScope with user details.
Future<void> runWithErrorReporting(Future<void> Function() appRunner) async {
  const dsn = String.fromEnvironment('SENTRY_DSN');
  if (dsn.isEmpty) {
    await appRunner();
    return;
  }
  await SentryFlutter.init(
    (options) {
      options.dsn = dsn;
      options.environment = const String.fromEnvironment('SENTRY_ENVIRONMENT', defaultValue: 'dev');
      options.sendDefaultPii = false;
      // Errors only for now; performance tracing costs quota.
      options.tracesSampleRate = 0;
    },
    appRunner: appRunner,
  );
}
