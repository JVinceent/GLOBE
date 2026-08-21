import { useMemo } from 'react';
import { useThemeStore } from '../state/themeStore';
import { darkColors, lightColors, brand, motion, statusColors } from './palette';
import { makeShadows } from './shadows';
import { radii, spacing } from './spacing';
import { fontFamily, fontSize, letterSpacing } from './typography';

/**
 * Single entry point primitives/screens use to read the design system. Never import
 * palette/spacing/typography modules directly in a screen — go through this hook so
 * theme mode switches propagate everywhere at once.
 */
export function useTheme() {
  const mode = useThemeStore((s) => s.mode);
  const colors = mode === 'dark' ? darkColors : lightColors;
  const shadows = useMemo(() => makeShadows(colors), [colors]);

  return {
    mode,
    colors,
    shadows,
    brand,
    motion,
    statusColors,
    radii,
    spacing,
    font: fontFamily,
    fontSize,
    letterSpacing,
  };
}

export type Theme = ReturnType<typeof useTheme>;
