import { Platform } from 'react-native';
import type { ThemeColors } from './palette';

export type ShadowStyle = {
  shadowColor: string;
  shadowOffset: { width: number; height: number };
  shadowOpacity: number;
  shadowRadius: number;
  elevation: number;
};

/**
 * Elevation presets standing in for the source's box-shadow declarations
 * (e.g. `box-shadow:0 4px 14px rgba(0,0,0,.2)` on cards, deeper glows on the
 * brand-blue hero cards). RN has no multi-layer shadow, so each preset picks
 * the visually dominant layer. `elevation` covers Android.
 */
export function makeShadows(colors: ThemeColors) {
  const base = colors.mode === 'dark' ? '#000000' : '#0f172a';
  const card: ShadowStyle = Platform.select({
    ios: { shadowColor: base, shadowOffset: { width: 0, height: 4 }, shadowOpacity: colors.mode === 'dark' ? 0.2 : 0.08, shadowRadius: 14, elevation: 3 },
    default: { shadowColor: base, shadowOffset: { width: 0, height: 4 }, shadowOpacity: colors.mode === 'dark' ? 0.2 : 0.08, shadowRadius: 14, elevation: 3 },
  })!;
  const cardHover: ShadowStyle = { ...card, shadowOpacity: colors.mode === 'dark' ? 0.3 : 0.12, shadowRadius: 24, elevation: 6 };
  const brandGlow: ShadowStyle = {
    shadowColor: colors.blueDeep,
    shadowOffset: { width: 0, height: 10 },
    shadowOpacity: 0.28,
    shadowRadius: 26,
    elevation: 8,
  };
  const emergencyGlow: ShadowStyle = {
    shadowColor: colors.emergency,
    shadowOffset: { width: 0, height: 10 },
    shadowOpacity: 0.35,
    shadowRadius: 26,
    elevation: 8,
  };
  return { card, cardHover, brandGlow, emergencyGlow };
}

export type Shadows = ReturnType<typeof makeShadows>;
