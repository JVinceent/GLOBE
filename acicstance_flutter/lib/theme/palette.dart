/// Design tokens ported 1:1 from the original INDEX.HTML `:root` /
/// `body.light-mode` custom-property system, via acicstance-app's
/// `app/theme/palette.ts` (which documents the exact HTML source lines).
/// Keep this file the single source of truth for color — screens/widgets
/// must read colors through [AppTheme]/[ThemeColors], never hardcode hex
/// elsewhere.
///
/// Source mapping (INDEX.HTML lines ~11-46):
///  - `:root` block            -> DARK theme (the HTML's default state is
///                                 reached by removing `light-mode` from &lt;body&gt;)
///  - `body.light-mode` block  -> LIGHT theme (the HTML actually boots with
///                                 this class applied — i.e. light is the
///                                 prototype's default look)
///
/// Brand blues/cyan, the emergency red, and radii/motion easings are shared
/// across both themes and are NOT re-declared per-theme in the source, so
/// they live in [Brand] below.
library;

import 'package:flutter/widgets.dart';

class Brand {
  const Brand._();

  static const blueDeep = Color(0xFF0A6DD8);
  static const blueMid = Color(0xFF1A8FE8);
  // blueLight differs per theme (dark: #38c4f0, light: #0071e3) — see ThemeColors.
  static const cyan = Color(0xFF00D4F5);
  static const onboardingBackdrop = Color(0xFFC5E5FA);
  static const onboardingNavy = Color(0xFF051A42);
  static const onboardingBlueStart = Color(0xFF0095FF);
  static const onboardingBlueEnd = Color(0xFF005CE8);
  static const emergency = Color(0xFFE5484D);
}

/// cubic-bezier control points, for use with Flutter's Curves.cubic(...).
class Motion {
  const Motion._();

  /// --ease-standard: critically-damped, no overshoot.
  static const standard = Cubic(0.16, 1, 0.3, 1);

  /// --ease-spring: under-damped, slight overshoot.
  static const spring = Cubic(0.34, 1.56, 0.64, 1);
}

enum ThemeMode2 { dark, light }

class ThemeColors {
  const ThemeColors({
    required this.mode,
    required this.blueDeep,
    required this.blueMid,
    required this.blueLight,
    required this.cyan,
    required this.success,
    required this.error,
    required this.warning,
    required this.emergency,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.border,
    required this.borderFocus,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.materialBg,
    required this.materialBorder,
    required this.shadowElev,
    required this.shadowElevHover,
  });

  final ThemeMode2 mode;
  final Color blueDeep;
  final Color blueMid;
  final Color blueLight;
  final Color cyan;
  final Color success;
  final Color error;
  final Color warning;
  final Color emergency;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color border;
  final Color borderFocus;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color materialBg;
  final Color materialBorder;

  /// Only meaningfully different in light mode; dark mode reuses the plain
  /// elevation shadow (see shadows.dart).
  final Color shadowElev;
  final Color shadowElevHover;

  /// Tappable text. Light mode needs a darker blue than [blueLight] to stay
  /// readable over the ambient gradient.
  Color get link => mode == ThemeMode2.light ? const Color(0xFF096BC9) : blueLight;

  /// Cooler, higher-contrast slate text for the sign-in screen, where the
  /// default light greys wash out. Dark mode is returned unchanged.
  ThemeColors get withSlateText => mode == ThemeMode2.dark
      ? this
      : ThemeColors(
          mode: mode,
          blueDeep: blueDeep,
          blueMid: blueMid,
          blueLight: blueLight,
          cyan: cyan,
          success: success,
          error: error,
          warning: warning,
          emergency: emergency,
          bg: bg,
          surface: surface,
          surface2: surface2,
          surface3: surface3,
          border: border,
          borderFocus: borderFocus,
          textPrimary: const Color(0xFF0F2747),
          textSecondary: const Color(0xFF475569),
          textTertiary: const Color(0xFF64748B), // placeholders
          materialBg: materialBg,
          materialBorder: materialBorder,
          shadowElev: shadowElev,
          shadowElevHover: shadowElevHover,
        );
}

const darkColors = ThemeColors(
  mode: ThemeMode2.dark,
  blueDeep: Brand.blueDeep,
  blueMid: Brand.blueMid,
  blueLight: Color(0xFF38C4F0),
  cyan: Brand.cyan,
  success: Color(0xFF34D399),
  error: Color(0xFFF87171),
  warning: Color(0xFFF5A623),
  emergency: Brand.emergency,
  bg: Color(0xFF080B14),
  surface: Color(0xFF0F172A),
  surface2: Color(0xFF161F35),
  surface3: Color(0xFF1E2943),
  border: Color(0xFF263248),
  borderFocus: Color(0xFF38C4F0),
  textPrimary: Color(0xFFF1F5F9),
  textSecondary: Color(0xFF94A3B8),
  textTertiary: Color(0xFF5C6B85),
  materialBg: Color(0xB80F172A), // rgba(15,23,42,0.72)
  materialBorder: Color(0x14FFFFFF), // rgba(255,255,255,0.08)
  shadowElev: Color(0x33000000), // rgba(0,0,0,0.2)
  shadowElevHover: Color(0x4D000000), // rgba(0,0,0,0.3)
);

const lightColors = ThemeColors(
  mode: ThemeMode2.light,
  blueDeep: Brand.blueDeep,
  blueMid: Brand.blueMid,
  blueLight: Color(0xFF0071E3),
  cyan: Brand.cyan,
  success: Color(0xFF248A3D),
  error: Color(0xFFD70015),
  warning: Color(0xFFC2760C),
  emergency: Brand.emergency,
  bg: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFF5F5F7),
  surface3: Color(0xFFECECEE),
  border: Color(0xFFE5E5EA),
  borderFocus: Color(0xFF0071E3),
  textPrimary: Color(0xFF1D1D1F),
  textSecondary: Color(0xFF6E6E73),
  textTertiary: Color(0xFFA1A1A6),
  materialBg: Color(0xB8FFFFFF), // rgba(255,255,255,0.72)
  materialBorder: Color(0x99FFFFFF), // rgba(255,255,255,0.6)
  shadowElev: Color(0x14000000), // rgba(0,0,0,0.08)
  shadowElevHover: Color(0x1A000000), // rgba(0,0,0,0.1)
);

class StatusColorPair {
  const StatusColorPair({required this.fg, required this.bg});
  final Color fg;
  final Color bg;
}

/// Status-pill colors, shared verbatim by both themes in the source
/// (`.inv-status.*`).
class StatusColors {
  const StatusColors._();

  static const positive = StatusColorPair(fg: Color(0xFF34D399), bg: Color(0x1F34D399));
  static const attention = StatusColorPair(fg: Color(0xFFF5A623), bg: Color(0x24F5A623));
  static const unavailable = StatusColorPair(fg: Color(0xFFF87171), bg: Color(0x1FF87171));
  static const informational = StatusColorPair(fg: Color(0xFF38C4F0), bg: Color(0x1F38C4F0));
}
