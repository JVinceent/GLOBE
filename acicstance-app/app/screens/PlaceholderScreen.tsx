import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { useTheme } from '../theme';

interface PlaceholderScreenProps {
  title: string;
  phase: string;
  /** false for the four tab roots, which have no back button in the source either */
  showBack?: boolean;
}

/**
 * Stand-in body for every screen not yet migrated. Exists ONLY so Phase 0's
 * navigation graph is fully traversable for the native smoke test — it renders no
 * feature UI and must be replaced (not extended) by the phase that owns the route,
 * per Migration.md's route -> phase mapping in app/navigation/types.ts.
 */
export function PlaceholderScreen({ title, phase, showBack = true }: PlaceholderScreenProps) {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation();

  return (
    <Screen>
      {showBack && navigation.canGoBack() ? (
        <View style={{ paddingHorizontal: spacing.xxl, paddingTop: spacing.md }}>
          <BackButton onPress={() => navigation.goBack()} accessibilityLabel={`Back from ${title}`} />
        </View>
      ) : null}
      <View style={styles.center}>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary, textAlign: 'center' }}>
          {title}
        </Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textTertiary, marginTop: 8, textAlign: 'center' }}>
          {phase} — not yet migrated
        </Text>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 24, gap: 4 },
});
