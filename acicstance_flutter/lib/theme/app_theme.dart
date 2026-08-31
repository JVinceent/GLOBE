import 'package:flutter/material.dart';
import 'palette.dart';
import 'shadows.dart';
import 'spacing.dart';
import 'typography.dart';

export 'palette.dart';
export 'shadows.dart';
export 'spacing.dart';
export 'typography.dart';

/// Single bundle screens/widgets read the design system through — the Dart
/// equivalent of acicstance-app's `useTheme()` hook (`app/theme/useTheme.ts`).
/// Never import palette/spacing/typography directly in a screen; read them
/// off `AppTheme.of(context)` so theme-mode switches propagate everywhere at
/// once.
class AppTheme {
  const AppTheme({required this.colors, required this.shadows});

  final ThemeColors colors;
  final AppShadows shadows;

  factory AppTheme.forMode(ThemeMode2 mode) {
    final colors = mode == ThemeMode2.dark ? darkColors : lightColors;
    return AppTheme(colors: colors, shadows: AppShadows.forColors(colors));
  }

  /// Reads the current [AppTheme] from the widget tree. Requires an
  /// [AppThemeScope] ancestor (installed once at the app root).
  static AppTheme of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppTheme.of() called with no AppThemeScope ancestor');
    return scope!.theme;
  }

  /// Builds the Material [ThemeData] for this mode, so standard widgets
  /// (Scaffold, AppBar, etc.) pick up the same tokens without every widget
  /// needing to read AppTheme explicitly.
  ThemeData toThemeData() {
    final brightness = colors.mode == ThemeMode2.dark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.blueDeep,
        brightness: brightness,
        primary: colors.blueDeep,
        secondary: colors.blueMid,
        surface: colors.surface,
        error: colors.error,
      ),
      textTheme: TextTheme(
        bodyMedium: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textPrimary),
      ),
      dividerColor: colors.border,
    );
  }
}

/// Installs an [AppTheme] into the widget tree. Rebuild this (e.g. from a
/// theme-mode ChangeNotifier) whenever [ThemeColors.mode] toggles.
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({super.key, required this.theme, required super.child});

  final AppTheme theme;

  @override
  bool updateShouldNotify(AppThemeScope oldWidget) => oldWidget.theme.colors.mode != theme.colors.mode;
}

/// Convenience mirror of `spacing`/`radii` re-exported through AppTheme's
/// module so screens can `import 'theme/app_theme.dart'` alone.
typedef AppSpacingTokens = AppSpacing;
typedef AppRadiiTokens = AppRadii;
