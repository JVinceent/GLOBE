/**
 * Design tokens ported 1:1 from the original INDEX.HTML `:root` / `body.light-mode`
 * custom-property system. Keep this file the single source of truth for color —
 * screens and components must reference `useTheme()` colors, never hardcode hex here.
 *
 * Source mapping (INDEX.HTML lines ~11-46):
 *  - `:root` block            -> DARK theme (the HTML's default state is reached by
 *                                 removing the `light-mode` class from <body>)
 *  - `body.light-mode` block  -> LIGHT theme (the HTML actually boots with this class
 *                                 applied, i.e. the prototype's default look is LIGHT)
 *
 * Brand blues/cyan, the emergency red, and radii/motion easings are shared across both
 * themes and are NOT re-declared per-theme in the source, so they live in `brand` below.
 */

export const brand = {
  blueDeep: '#0a6dd8',
  blueMid: '#1a8fe8',
  // blueLight differs per theme (dark: #38c4f0, light: #0071e3) — see ThemeColors below.
  cyan: '#00d4f5',
  emergency: '#e5484d',
} as const;

/** cubic-bezier control points, for use with Reanimated's Easing.bezier(...) */
export const motion = {
  standard: [0.16, 1, 0.3, 1] as const, // --ease-standard: critically-damped, no overshoot
  spring: [0.34, 1.56, 0.64, 1] as const, // --ease-spring: under-damped, slight overshoot
} as const;

export interface ThemeColors {
  mode: 'dark' | 'light';
  blueDeep: string;
  blueMid: string;
  blueLight: string;
  cyan: string;
  success: string;
  error: string;
  warning: string;
  emergency: string;
  bg: string;
  surface: string;
  surface2: string;
  surface3: string;
  border: string;
  borderFocus: string;
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
  materialBg: string;
  materialBorder: string;
  /** only meaningfully different in light mode; dark mode reuses the plain elevation shadow */
  shadowElev: string;
  shadowElevHover: string;
}

export const darkColors: ThemeColors = {
  mode: 'dark',
  blueDeep: brand.blueDeep,
  blueMid: brand.blueMid,
  blueLight: '#38c4f0',
  cyan: brand.cyan,
  success: '#34d399',
  error: '#f87171',
  warning: '#f5a623',
  emergency: brand.emergency,
  bg: '#080b14',
  surface: '#0f172a',
  surface2: '#161f35',
  surface3: '#1e2943',
  border: '#263248',
  borderFocus: '#38c4f0',
  textPrimary: '#f1f5f9',
  textSecondary: '#94a3b8',
  textTertiary: '#5c6b85',
  materialBg: 'rgba(15,23,42,0.72)',
  materialBorder: 'rgba(255,255,255,0.08)',
  shadowElev: 'rgba(0,0,0,0.2)',
  shadowElevHover: 'rgba(0,0,0,0.3)',
};

export const lightColors: ThemeColors = {
  mode: 'light',
  blueDeep: brand.blueDeep,
  blueMid: brand.blueMid,
  blueLight: '#0071e3',
  cyan: brand.cyan,
  success: '#248a3d',
  error: '#d70015',
  warning: '#c2760c',
  emergency: brand.emergency,
  bg: '#ffffff',
  surface: '#ffffff',
  surface2: '#f5f5f7',
  surface3: '#ececee',
  border: '#e5e5ea',
  borderFocus: '#0071e3',
  textPrimary: '#1d1d1f',
  textSecondary: '#6e6e73',
  textTertiary: '#a1a1a6',
  materialBg: 'rgba(255,255,255,0.72)',
  materialBorder: 'rgba(255,255,255,0.6)',
  shadowElev: 'rgba(0,0,0,0.08)',
  shadowElevHover: 'rgba(0,0,0,0.1)',
};

/** Status-pill colors, shared verbatim by both themes in the source (.inv-status.*) */
export const statusColors = {
  positive: { fg: '#34d399', bg: 'rgba(52,211,153,0.12)' },
  attention: { fg: '#f5a623', bg: 'rgba(245,166,35,0.14)' },
  unavailable: { fg: '#f87171', bg: 'rgba(248,113,113,0.12)' },
  informational: { fg: '#38c4f0', bg: 'rgba(56,196,240,0.12)' },
} as const;
