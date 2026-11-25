import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'data/backend.dart';
import 'observability.dart';
import 'router/app_router.dart';
import 'state/auth_store.dart';
import 'state/notifications_store.dart';
import 'state/theme_store.dart';
import 'state/toast_store.dart';
import 'theme/app_theme.dart';
import 'widgets/app_toast.dart';
import 'widgets/update_gate.dart';

/// Bootstrap, mirroring acicstance-app's `App.tsx`: install the theme/auth/
/// toast stores at the root (RN equivalent: Zustand stores, module-level
/// singletons implicitly available everywhere) and hand the router a
/// rebuilding [AppTheme] whenever theme mode changes.
Future<void> main() async {
  // Sentry wraps everything when SENTRY_DSN is set (see observability.dart).
  await runWithErrorReporting(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // Picks fixture vs Supabase from --dart-define (see data/backend.dart).
    final repositories = await Repositories.initialize();
    runApp(AcicstanceApp(repositories: repositories));
  });
}

class AcicstanceApp extends StatefulWidget {
  const AcicstanceApp({super.key, this.repositories});

  /// Data source for every screen. `main()` passes the build-time choice;
  /// when omitted (tests), local fixtures are used.
  final Repositories? repositories;

  @override
  State<AcicstanceApp> createState() => _AcicstanceAppState();
}

class _AcicstanceAppState extends State<AcicstanceApp> {
  late final Repositories _repositories = widget.repositories ?? Repositories.fixture();
  final _themeStore = ThemeStore();
  late final AuthStore _authStore = AuthStore(_repositories.auth);

  /// Session restore runs while the splash plays; the splash awaits it
  /// before choosing Home (still signed in) vs Auth.
  final _toastStore = ToastStore();
  final _notificationsStore = NotificationsStore();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final restored = _authStore.restore();
    // A Google sign-in that never finished its profile step goes back to
    // Auth, which resumes that step.
    _router = buildAppRouter(isSignedIn: () async => !((await restored)?.needsProfile ?? true));
    _themeStore.hydrate();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ..._repositories.providers,
        ChangeNotifierProvider.value(value: _themeStore),
        ChangeNotifierProvider.value(value: _authStore),
        ChangeNotifierProvider.value(value: _toastStore),
        ChangeNotifierProvider.value(value: _notificationsStore),
      ],
      child: Consumer<ThemeStore>(
        builder: (context, themeStore, _) {
          final appTheme = AppTheme.forMode(themeStore.mode);
          return AppThemeScope(
            theme: appTheme,
            child: MaterialApp.router(
              title: 'aCICStance',
              debugShowCheckedModeBanner: false,
              theme: appTheme.toThemeData(),
              routerConfig: _router,
              // Mounts AppToast once, above every route — the Flutter
              // equivalent of RN mounting <Toast /> as a NavigationContainer
              // sibling (app_toast.dart doc comment / App.tsx).
              builder: (context, child) => UpdateGate(
                child: Stack(
                  children: [
                    ?child,
                    const AppToast(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
