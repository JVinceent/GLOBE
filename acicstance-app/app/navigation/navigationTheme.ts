import { DarkTheme, DefaultTheme, Theme } from '@react-navigation/native';
import type { ThemeColors } from '../theme';

/** Adapts our design tokens to React Navigation's Theme shape (screen background,
 * header/border colors) so native-stack transitions never flash an unthemed color. */
export function makeNavigationTheme(colors: ThemeColors): Theme {
  const base = colors.mode === 'dark' ? DarkTheme : DefaultTheme;
  return {
    ...base,
    colors: {
      ...base.colors,
      primary: colors.blueLight,
      background: colors.bg,
      card: colors.surface,
      text: colors.textPrimary,
      border: colors.border,
      notification: colors.error,
    },
  };
}
