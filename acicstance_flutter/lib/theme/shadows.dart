/// Elevation presets standing in for the source's box-shadow declarations
/// (e.g. `box-shadow:0 4px 14px rgba(0,0,0,.2)` on cards, deeper glows on the
/// brand-blue hero cards). Ported from acicstance-app's `app/theme/shadows.ts`.
/// Flutter's [BoxShadow] is a single native shape (unlike RN, which had to
/// branch between iOS/Android shadow* props and web's boxShadow) so this is a
/// direct port, one preset per source layer.
library;

import 'package:flutter/widgets.dart';
import 'palette.dart';

class AppShadows {
  const AppShadows({
    required this.card,
    required this.cardHover,
    required this.brandGlow,
    required this.emergencyGlow,
  });

  final List<BoxShadow> card;
  final List<BoxShadow> cardHover;
  final List<BoxShadow> brandGlow;
  final List<BoxShadow> emergencyGlow;

  factory AppShadows.forColors(ThemeColors colors) {
    final base = colors.mode == ThemeMode2.dark ? const Color(0xFF000000) : const Color(0xFF0F172A);
    final isDark = colors.mode == ThemeMode2.dark;

    return AppShadows(
      card: [
        BoxShadow(
          color: base.withValues(alpha: isDark ? 0.2 : 0.08),
          offset: const Offset(0, 4),
          blurRadius: 14,
        ),
      ],
      cardHover: [
        BoxShadow(
          color: base.withValues(alpha: isDark ? 0.3 : 0.12),
          offset: const Offset(0, 4),
          blurRadius: 24,
        ),
      ],
      brandGlow: [
        BoxShadow(
          color: colors.blueDeep.withValues(alpha: 0.28),
          offset: const Offset(0, 10),
          blurRadius: 26,
        ),
      ],
      emergencyGlow: [
        BoxShadow(
          color: colors.emergency.withValues(alpha: 0.35),
          offset: const Offset(0, 10),
          blurRadius: 26,
        ),
      ],
    );
  }
}
