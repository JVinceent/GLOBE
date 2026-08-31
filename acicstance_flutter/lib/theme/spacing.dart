/// Spacing scale distilled from the source's recurring paddings/margins
/// (screen gutter 22px, card padding 14-20px, stack gaps 8-14px).
/// Ported 1:1 from acicstance-app's `app/theme/spacing.ts`.
library;

class AppSpacing {
  const AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 10.0;
  static const lg = 14.0;
  static const xl = 18.0;
  static const xxl = 22.0; // screen-edge gutter, matches INDEX.HTML's `padding: ... 22px`
  static const xxxl = 28.0;
}

class AppRadii {
  const AppRadii._();

  static const sm = 8.0; // --radius-sm
  static const md = 14.0; // --radius
  static const lg = 20.0; // "premium card" surfaces (ns-card, progress-card, tx-history, rw-balance)
  static const pill = 999.0;
}
