/**
 * Font families + a small size/weight scale, ported from INDEX.HTML's two-family system:
 *  - Poppins (600/700/800) — headings, brand name, card titles, numeric emphasis
 *  - Inter (400/500/600/700/800) — everything else (body, labels, buttons)
 *
 * Loaded natively via @expo-google-fonts/* in App.tsx (see native smoke test in
 * app/testing). Font family keys below match the `useFonts()` map keys exactly.
 */
export const fontFamily = {
  poppinsSemiBold: 'Poppins_600SemiBold',
  poppinsBold: 'Poppins_700Bold',
  poppinsExtraBold: 'Poppins_800ExtraBold',
  interRegular: 'Inter_400Regular',
  interMedium: 'Inter_500Medium',
  interSemiBold: 'Inter_600SemiBold',
  interBold: 'Inter_700Bold',
  interExtraBold: 'Inter_800ExtraBold',
} as const;

export const fontsToLoad = {
  Poppins_600SemiBold: require('@expo-google-fonts/poppins/600SemiBold/Poppins_600SemiBold.ttf'),
  Poppins_700Bold: require('@expo-google-fonts/poppins/700Bold/Poppins_700Bold.ttf'),
  Poppins_800ExtraBold: require('@expo-google-fonts/poppins/800ExtraBold/Poppins_800ExtraBold.ttf'),
  Inter_400Regular: require('@expo-google-fonts/inter/400Regular/Inter_400Regular.ttf'),
  Inter_500Medium: require('@expo-google-fonts/inter/500Medium/Inter_500Medium.ttf'),
  Inter_600SemiBold: require('@expo-google-fonts/inter/600SemiBold/Inter_600SemiBold.ttf'),
  Inter_700Bold: require('@expo-google-fonts/inter/700Bold/Inter_700Bold.ttf'),
  Inter_800ExtraBold: require('@expo-google-fonts/inter/800ExtraBold/Inter_800ExtraBold.ttf'),
};

/** rem (1rem = 16px in the source's browser context) -> px, rounded to the nearest .5 */
const rem = (n: number) => Math.round(n * 16 * 2) / 2;

export const fontSize = {
  xs: rem(0.6), // 9.5 — smallest uppercase labels (rw-stat-label)
  sm: rem(0.68), // 11 — eyebrow/status labels
  base: rem(0.8), // 13 — default body text
  md: rem(0.86), // 13.5 — card titles, list item names
  lg: rem(0.92), // 15 — buttons, points-value suffix
  xl: rem(1.05), // 17 — section titles (fb-title)
  xxl: rem(1.3), // 21 — brand name
  display: rem(1.55), // 25 — points balance
  displayLg: rem(2.1), // 34 — rewards balance number
} as const;

export const letterSpacing = {
  tight: 0,
  wide: 0.3, // .02em @ 15px
  wider: 1, // .07-.09em uppercase eyebrows
} as const;
