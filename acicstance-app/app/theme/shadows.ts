import { Platform } from 'react-native';
import type { ThemeColors } from './palette';

export type ShadowStyle = Record<string, unknown>;

interface ShadowSpec {
  color: string;
  offset: { width: number; height: number };
  opacity: number;
  radius: number;
  elevation: number;
}

function hexToRgba(hex: string, alpha: number): string {
  const h = hex.replace('#', '');
  const r = parseInt(h.length === 3 ? h[0] + h[0] : h.slice(0, 2), 16);
  const g = parseInt(h.length === 3 ? h[1] + h[1] : h.slice(2, 4), 16);
  const b = parseInt(h.length === 3 ? h[2] + h[2] : h.slice(4, 6), 16);
  return `rgba(${r},${g},${b},${alpha})`;
}

/**
 * `shadowColor`/`shadowOffset`/`shadowOpacity`/`shadowRadius` are the correct,
 * only way to draw a shadow on iOS/Android, but react-native-web deprecates
 * them in favor of the CSS `boxShadow` shorthand (and warns on every render
 * otherwise) — so build the right shape per platform from one spec instead of
 * hand-writing both.
 */
function toShadowStyle(spec: ShadowSpec): ShadowStyle {
  if (Platform.OS === 'web') {
    return {
      boxShadow: `${spec.offset.width}px ${spec.offset.height}px ${spec.radius}px ${hexToRgba(spec.color, spec.opacity)}`,
    };
  }
  return {
    shadowColor: spec.color,
    shadowOffset: spec.offset,
    shadowOpacity: spec.opacity,
    shadowRadius: spec.radius,
    elevation: spec.elevation, // Android
  };
}

/**
 * Elevation presets standing in for the source's box-shadow declarations
 * (e.g. `box-shadow:0 4px 14px rgba(0,0,0,.2)` on cards, deeper glows on the
 * brand-blue hero cards). RN has no multi-layer shadow, so each preset picks
 * the visually dominant layer.
 */
export function makeShadows(colors: ThemeColors) {
  const base = colors.mode === 'dark' ? '#000000' : '#0f172a';
  const card = toShadowStyle({ color: base, offset: { width: 0, height: 4 }, opacity: colors.mode === 'dark' ? 0.2 : 0.08, radius: 14, elevation: 3 });
  const cardHover = toShadowStyle({ color: base, offset: { width: 0, height: 4 }, opacity: colors.mode === 'dark' ? 0.3 : 0.12, radius: 24, elevation: 6 });
  const brandGlow = toShadowStyle({ color: colors.blueDeep, offset: { width: 0, height: 10 }, opacity: 0.28, radius: 26, elevation: 8 });
  const emergencyGlow = toShadowStyle({ color: colors.emergency, offset: { width: 0, height: 10 }, opacity: 0.35, radius: 26, elevation: 8 });
  return { card, cardHover, brandGlow, emergencyGlow };
}

export type Shadows = ReturnType<typeof makeShadows>;
