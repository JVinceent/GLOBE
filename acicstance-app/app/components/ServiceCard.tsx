import React from 'react';
import { ImageBackground, Pressable, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Path } from 'react-native-svg';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../theme';
import type { Service } from '../data/types';

interface ServiceCardProps {
  service: Service;
  icon: React.ReactNode;
  onPress?: () => void;
  /** fixed width for the Home carousel; omit to fill the row (All Services directory
   * renders these as ProfileRow instead, so this component always assumes carousel
   * sizing — see app/components/ProfileRow.tsx for the directory's list-row shape). */
  width?: number;
}

/** Ports `.service-card` (+ `.has-photo` for Free Printing's photo hero card). Same
 * per-service two-color wash technique as the source: a dark-family gradient by
 * default, swapped for the light family in light mode. */
export function ServiceCard({ service, icon, onPress, width = 300 }: ServiceCardProps) {
  const { colors, mode, spacing, shadows, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));
  const [g1, g2] = mode === 'dark' ? service.gradDark : service.gradLight;
  const textColor = service.hasPhoto ? '#fff' : colors.textPrimary;
  const descColor = service.hasPhoto ? 'rgba(255,255,255,0.88)' : colors.textSecondary;
  const openColor = service.hasPhoto ? '#8ecbff' : colors.blueLight;

  const body = (
    // `position:relative` here is load-bearing, not decorative: in this
    // environment's Chromium, an <Svg> that's a sibling of a preceding
    // `position:absolute` element (the card's background LinearGradient)
    // paints nothing unless it — or a wrapper around it — establishes its
    // own stacking context. Verified empirically (isolated repro outside
    // React entirely); Splash/Onboarding's icon tiles don't hit this
    // because their icon is a CHILD of the gradient, not a sibling to one.
    <View style={styles.bodyStack}>
      <View style={[styles.icon, { marginBottom: spacing.lg }]}>
        <LinearGradient colors={service.iconGrad} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
        <View style={styles.iconGlyph}>{icon}</View>
      </View>
      <View style={service.hasPhoto ? styles.photoTextGroup : styles.flexFill}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.lg, color: textColor, marginBottom: 6 }}>
          {service.name}
        </Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: descColor, lineHeight: fontSize.base * 1.45 }}>
          {service.desc}
        </Text>
        <View style={[styles.openRow, { marginTop: spacing.lg }]}>
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: openColor, marginRight: 5 }}>
            Tap to open
          </Text>
          <Svg width={13} height={13} viewBox="0 0 24 24" fill="none" stroke={openColor} strokeWidth={2.5}>
            <Path d="M5 12h14M13 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </View>
      </View>
    </View>
  );

  return (
    <Pressable
      onPress={onPress}
      onPressIn={() => (scale.value = withTiming(0.98, { duration: 100 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
    >
      <Animated.View style={[animatedStyle, { width, minHeight: service.hasPhoto ? 250 : 210, borderRadius: 20 }, shadows.card]}>
        {service.hasPhoto && service.image ? (
          <ImageBackground
            source={service.image}
            style={[styles.card, { borderRadius: 20, padding: spacing.xl, overflow: 'hidden', backgroundColor: g1 }]}
            imageStyle={{ borderRadius: 20 }}
          >
            <LinearGradient
              colors={mode === 'dark' ? ['rgba(5,12,26,0.1)', 'rgba(5,12,26,0.62)', 'rgba(5,12,26,0.99)'] : ['rgba(219,234,254,0.08)', 'rgba(219,234,254,0.58)', 'rgba(219,234,254,0.99)']}
              locations={[0, 0.6, 1]}
              style={StyleSheet.absoluteFill}
            />
            {body}
          </ImageBackground>
        ) : (
          <View style={[styles.card, { borderRadius: 20, padding: spacing.xl, backgroundColor: g1 }]}>
            <LinearGradient colors={[g1, g2]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
            {body}
          </View>
        )}
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: { flex: 1 },
  bodyStack: { flex: 1, position: 'relative' },
  icon: { width: 46, height: 46, borderRadius: 12, overflow: 'hidden' },
  iconGlyph: { position: 'relative', width: '100%', height: '100%', alignItems: 'center', justifyContent: 'center' },
  flexFill: { flex: 1 },
  photoTextGroup: { marginTop: 'auto' },
  openRow: { flexDirection: 'row', alignItems: 'center' },
});
