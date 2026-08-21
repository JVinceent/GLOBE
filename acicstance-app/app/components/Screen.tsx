import React from 'react';
import { ScrollView, StyleSheet, View, ViewStyle } from 'react-native';
import { SafeAreaView, Edge } from 'react-native-safe-area-context';
import { useTheme } from '../theme';

interface ScreenProps {
  children: React.ReactNode;
  /** false for screens that manage their own scrolling (e.g. a FlatList) */
  scroll?: boolean;
  edges?: Edge[];
  contentStyle?: ViewStyle;
  style?: ViewStyle;
  /** optional ref to the underlying ScrollView, for screens that need to
   * `scrollTo` programmatically (e.g. Rewards' `scrollIntoView`-equivalent
   * quick-redeem button, Migration.md Phase 6). No-op when `scroll` is false. */
  scrollRef?: React.RefObject<ScrollView | null>;
}

/**
 * Root container for every screen. INDEX.HTML wraps every view in a decorative
 * `.phone-frame` bezel — that's a marketing-mockup device chrome, not part of the
 * app itself, so it is intentionally NOT reproduced here: a real device already
 * provides its own frame. What IS ported is the frame's content behavior: a
 * themed background, safe-area insets, and (for scrollable views) a hidden
 * scrollbar with the same top/bottom breathing room as `.home-content` etc.
 */
export function Screen({ children, scroll = false, edges = ['top', 'bottom'], contentStyle, style, scrollRef }: ScreenProps) {
  const { colors } = useTheme();

  return (
    <SafeAreaView edges={edges} style={[styles.flex, { backgroundColor: colors.bg }, style]}>
      {scroll ? (
        <ScrollView
          ref={scrollRef}
          style={styles.flex}
          contentContainerStyle={[styles.scrollContent, contentStyle]}
          showsVerticalScrollIndicator={false}
        >
          {children}
        </ScrollView>
      ) : (
        <View style={[styles.flex, contentStyle]}>{children}</View>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  scrollContent: { paddingBottom: 20 },
});
