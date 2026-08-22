import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';

interface ModeCardProps {
  icon: React.ReactNode;
  name: string;
  desc: string;
  selected: boolean;
  onPress: () => void;
}

/** Ports `.ss-mode-card` (~line 785) — the Granting/Borrowing mode selector.
 * The selected state's gradient wash (`rgba(10,109,216,.16)` ->
 * `rgba(56,196,240,.1)`) is a literal, theme-independent color pair in the
 * source (not a CSS var), so it's reproduced literally here too rather than
 * mapped to a theme token. */
export function ModeCard({ icon, name, desc, selected, onPress }: ModeCardProps) {
  const { colors, radii, font, fontSize } = useTheme();

  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.card,
        { borderRadius: radii.md, backgroundColor: colors.surface2 },
        selected && { borderColor: colors.blueLight, borderWidth: 1.5 },
      ]}
    >
      {selected ? (
        <LinearGradient
          colors={['rgba(10,109,216,0.16)', 'rgba(56,196,240,0.1)']}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
          style={[StyleSheet.absoluteFill, { borderRadius: radii.md }]}
        />
      ) : null}
      <View style={styles.icon}>{icon}</View>
      <View style={styles.textCol}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: selected ? colors.blueLight : colors.textPrimary }}>
          {name}
        </Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, lineHeight: fontSize.sm * 1.4 }}>
          {desc}
        </Text>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: { flexDirection: 'row', alignItems: 'flex-start', gap: 12, padding: 14, borderWidth: 1.5, borderColor: 'transparent' },
  icon: { width: 32, height: 32, alignItems: 'center', justifyContent: 'center', flexShrink: 0 },
  textCol: { flex: 1, minWidth: 0, gap: 3 },
});
