/// Font families + a small size/weight scale, ported from INDEX.HTML's
/// two-family system via acicstance-app's `app/theme/typography.ts`:
///  - Poppins (400/500/600/700/800) — headings, brand name, card titles,
///    numeric emphasis, and onboarding copy
///  - Inter (400/500/600/700/800) — everything else (body, labels, buttons)
///
/// Loaded via google_fonts (RN equivalent: @expo-google-fonts/*). Prefer the
/// [AppFont] helpers below over raw GoogleFonts calls so weight/family choices
/// stay centralized.
library;

import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFont {
  const AppFont._();

  static TextStyle poppinsRegular({double? fontSize, Color? color}) =>
      GoogleFonts.poppins(fontWeight: FontWeight.w400, fontSize: fontSize, color: color);

  static TextStyle poppinsMedium({double? fontSize, Color? color}) =>
      GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: fontSize, color: color);

  static TextStyle poppinsSemiBold({double? fontSize, Color? color}) =>
      GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: fontSize, color: color);

  static TextStyle poppinsBold({double? fontSize, Color? color}) =>
      GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: fontSize, color: color);

  static TextStyle poppinsExtraBold({double? fontSize, Color? color}) =>
      GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: fontSize, color: color);

  static TextStyle interRegular({double? fontSize, Color? color}) =>
      GoogleFonts.inter(fontWeight: FontWeight.w400, fontSize: fontSize, color: color);

  static TextStyle interMedium({double? fontSize, Color? color}) =>
      GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: fontSize, color: color);

  static TextStyle interSemiBold({double? fontSize, Color? color}) =>
      GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: fontSize, color: color);

  static TextStyle interBold({double? fontSize, Color? color}) =>
      GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: fontSize, color: color);

  static TextStyle interExtraBold({double? fontSize, Color? color}) =>
      GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: fontSize, color: color);
}

/// rem (1rem = 16px in the source's browser context) -> px, rounded to the
/// nearest .5, matching typography.ts's `rem()` helper exactly.
double _rem(double n) => (n * 16 * 2).roundToDouble() / 2;

class AppFontSize {
  const AppFontSize._();

  static final xs = _rem(0.6); // 9.5 — smallest uppercase labels (rw-stat-label)
  static final sm = _rem(0.68); // 11 — eyebrow/status labels
  static final base = _rem(0.8); // 13 — default body text
  static final md = _rem(0.86); // 13.5 — card titles, list item names
  static final lg = _rem(0.92); // 15 — buttons, points-value suffix
  static final xl = _rem(1.05); // 17 — section titles (fb-title)
  static final xxl = _rem(1.3); // 21 — brand name
  static final display = _rem(1.55); // 25 — points balance
  static final displayLg = _rem(2.1); // 34 — rewards balance number
}

class AppLetterSpacing {
  const AppLetterSpacing._();

  static const tight = 0.0;
  static const wide = 0.3; // .02em @ 15px
  static const wider = 1.0; // .07-.09em uppercase eyebrows
}
