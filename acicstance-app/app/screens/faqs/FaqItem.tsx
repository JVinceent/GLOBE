import React, { useState } from 'react';
import { LayoutChangeEvent, Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import type { FaqEntry } from '../../data/types';

interface FaqItemProps {
  faq: FaqEntry;
}

/**
 * Ports `.faq-item`/`.faq-q`/`.faq-a` (~line 373-379, wired up per-row in
 * `faqs.forEach`, ~line 3478-3494) — an independent accordion row: each
 * FAQ tracks its own open/closed state (the source never closes sibling
 * rows when one opens), the chevron rotates 90deg (not 180deg like
 * Transaction History's single "View all" toggle, Phase 5), and the answer
 * expands via the same measured-height Reanimated technique established by
 * `inbox/TransactionHistory.tsx`.
 */
export function FaqItem({ faq }: FaqItemProps) {
  const { colors, radii, shadows, font, fontSize } = useTheme();
  const [open, setOpen] = useState(false);
  const height = useSharedValue(0);
  const measured = useSharedValue(0);
  const chevronRotate = useSharedValue(0);

  const onAnswerLayout = (e: LayoutChangeEvent) => {
    measured.value = e.nativeEvent.layout.height;
  };

  const toggle = () => {
    const next = !open;
    setOpen(next);
    chevronRotate.value = withTiming(next ? 1 : 0, { duration: 200 });
    height.value = withTiming(next ? measured.value : 0, { duration: 300, easing: Easing.out(Easing.cubic) });
  };

  const heightStyle = useAnimatedStyle(() => ({ height: height.value }));
  const chevronStyle = useAnimatedStyle(() => ({ transform: [{ rotate: `${chevronRotate.value * 90}deg` }] }));

  return (
    <View style={[shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, paddingHorizontal: 16 }]}>
      <Pressable onPress={toggle} style={[styles.question, { paddingVertical: 14 }]} accessibilityRole="button" accessibilityState={{ expanded: open }}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary, flex: 1, minWidth: 0 }}>
          {faq.q}
        </Text>
        <Animated.View style={chevronStyle}>
          <Svg width={15} height={15} viewBox="0 0 24 24" fill="none" stroke={colors.textTertiary} strokeWidth={2.3}>
            <Path d="M9 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </Animated.View>
      </Pressable>

      <Animated.View style={[styles.answerClip, heightStyle]}>
        <View onLayout={onAnswerLayout} style={styles.answerInner}>
          <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.5, paddingBottom: 14 }}>
            {faq.a}
          </Text>
        </View>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  question: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 12 },
  answerClip: { overflow: 'hidden' },
  answerInner: { position: 'absolute', left: 0, right: 0, top: 0 },
});
