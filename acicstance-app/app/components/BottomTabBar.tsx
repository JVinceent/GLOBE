import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import { BlurView } from 'expo-blur';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Circle, Path, Rect } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import type { BottomTabBarProps } from '@react-navigation/bottom-tabs';
import { useTheme } from '../theme';
import { showToast } from '../state/toastStore';

const ICONS: Record<string, (color: string) => React.ReactNode> = {
  Home: (color) => (
    <Svg width={21} height={21} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M3 11l9-8 9 8" strokeLinecap="round" strokeLinejoin="round" />
      <Path d="M5 10v10h14V10" strokeLinecap="round" strokeLinejoin="round" />
    </Svg>
  ),
  Inbox: (color) => (
    <Svg width={21} height={21} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Rect x={3} y={5} width={18} height={14} rx={2} />
      <Path d="M3 6l9 7 9-7" strokeLinecap="round" strokeLinejoin="round" />
    </Svg>
  ),
  Rewards: (color) => (
    <Svg width={21} height={21} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Rect x={3} y={8} width={18} height={13} rx={1} />
      <Path d="M12 8v13M3 12h18" strokeLinecap="round" />
      <Path d="M12 8c-2 0-3.5-1-3.5-2.5S9.5 3 11 3.5 12 6 12 8zM12 8c2 0 3.5-1 3.5-2.5S13.5 3 12 3.5 12 6 12 8z" />
    </Svg>
  ),
  Profile: (color) => (
    <Svg width={21} height={21} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Circle cx={12} cy={8} r={4} />
      <Path d="M4 21c0-4 3.5-7 8-7s8 3 8 7" strokeLinecap="round" />
    </Svg>
  ),
};

/**
 * Ports `.bottom-nav` — a frosted "material" tab bar (expo-blur stands in for the
 * source's `backdrop-filter: blur(20px) saturate(180%)`) with the brand-gradient FAB
 * floating in the middle, exactly as laid out in the source: Home, Inbox, FAB,
 * Rewards, Profile. The FAB is wired to the same "this screen isn't built yet."
 * stub as the source's `#fabBtn` — do not invent a destination for it.
 */
export function BottomTabBar({ state, descriptors, navigation }: BottomTabBarProps) {
  const { colors, shadows } = useTheme();
  const insets = useSafeAreaInsets();

  return (
    <BlurView
      intensity={40}
      tint={colors.mode === 'dark' ? 'dark' : 'light'}
      style={[styles.bar, { paddingBottom: insets.bottom + 14, borderTopColor: colors.materialBorder }]}
    >
      {state.routes.slice(0, 2).map((route, index) => renderItem(route, index))}

      <Pressable
        accessibilityLabel="Open aCICS services"
        onPress={() => showToast('aCICS quick actions — this screen isn’t built yet.')}
        style={styles.fabWrap}
      >
        <LinearGradient colors={[colors.blueLight, colors.blueMid]} style={[styles.fab, { borderColor: colors.surface }, shadows.brandGlow]}>
          <Svg width={24} height={24} viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth={2}>
            <Circle cx={12} cy={12} r={9} />
            <Path d="M12 8v8M8 12h8" strokeLinecap="round" />
          </Svg>
        </LinearGradient>
      </Pressable>

      {state.routes.slice(2).map((route, index) => renderItem(route, index + 2))}
    </BlurView>
  );

  function renderItem(route: (typeof state.routes)[number], index: number) {
    const { options } = descriptors[route.key];
    const isFocused = state.index === index;
    const label = (options.tabBarLabel as string) ?? options.title ?? route.name;
    const color = isFocused ? colors.blueLight : colors.textTertiary;

    const onPress = () => {
      const event = navigation.emit({ type: 'tabPress', target: route.key, canPreventDefault: true });
      if (!isFocused && !event.defaultPrevented) {
        navigation.navigate(route.name);
      }
    };

    return (
      <Pressable key={route.key} accessibilityRole="button" accessibilityLabel={label} onPress={onPress} style={styles.item}>
        {ICONS[route.name]?.(color)}
        <Text style={[styles.itemLabel, { color }]}>{label}</Text>
      </Pressable>
    );
  }
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-around',
    paddingTop: 10,
    paddingHorizontal: 12,
    borderTopWidth: 1,
    overflow: 'hidden',
  },
  item: { alignItems: 'center', gap: 3, paddingVertical: 4, paddingHorizontal: 6 },
  itemLabel: { fontSize: 10, fontWeight: '600' },
  fabWrap: { marginTop: -30 },
  fab: { width: 52, height: 52, borderRadius: 26, alignItems: 'center', justifyContent: 'center', borderWidth: 5 },
});
