/**
 * Spacing scale distilled from the source's recurring paddings/margins
 * (screen gutter 22px, card padding 14-20px, stack gaps 8-14px).
 */
export const spacing = {
  xs: 4,
  sm: 8,
  md: 10,
  lg: 14,
  xl: 18,
  xxl: 22, // screen-edge gutter, matches INDEX.HTML's `padding: ... 22px`
  xxxl: 28,
} as const;

export const radii = {
  sm: 8, // --radius-sm
  md: 14, // --radius
  lg: 20, // used by "premium card" surfaces (ns-card, progress-card, tx-history, rw-balance)
  pill: 999,
} as const;
