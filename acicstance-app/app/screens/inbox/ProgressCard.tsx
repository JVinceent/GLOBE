import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import type { QueueStage } from '../../data/types';

interface ProgressCardProps {
  waitLabel: string;
  stages: QueueStage[];
}

/** Ports `.progress-card` (~line 1130) — a segmented status track plus a
 * stage dot/label row underneath it, both driven by the same per-stage
 * `state` ('done' | 'active' | 'pending'). */
export function ProgressCard({ waitLabel, stages }: ProgressCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize, letterSpacing } = useTheme();

  return (
    <View
      style={{
        marginHorizontal: spacing.xxl,
        marginBottom: spacing.lg,
        backgroundColor: colors.surface,
        borderRadius: radii.lg,
        padding: spacing.xl,
        ...shadows.card,
      }}
    >
      <View style={styles.top}>
        <Text
          style={{
            fontFamily: font.interBold,
            fontSize: fontSize.sm,
            color: colors.textTertiary,
            textTransform: 'uppercase',
            letterSpacing: letterSpacing.wider,
          }}
        >
          Status
        </Text>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.blueLight }}>{waitLabel}</Text>
      </View>

      <View style={styles.track}>
        {stages.map((stage, i) => (
          <View
            key={i}
            style={[
              styles.seg,
              {
                backgroundColor: stage.state === 'done' ? colors.success : stage.state === 'active' ? colors.blueLight : colors.border,
              },
            ]}
          />
        ))}
      </View>

      <View style={styles.stagesRow}>
        {stages.map((stage) => {
          const emphasized = stage.state === 'done' || stage.state === 'active';
          return (
            <View key={stage.label} style={styles.stage}>
              <View style={styles.dotWrap}>
                {stage.state === 'active' ? (
                  <View style={[styles.dotRing, { backgroundColor: `${colors.blueLight}33` }]} />
                ) : null}
                <View
                  style={[
                    styles.dot,
                    { backgroundColor: stage.state === 'done' ? colors.success : stage.state === 'active' ? colors.blueLight : colors.border },
                  ]}
                />
              </View>
              <Text
                style={{
                  fontFamily: emphasized ? font.interBold : font.interSemiBold,
                  fontSize: 9.5,
                  color: emphasized ? colors.textSecondary : colors.textTertiary,
                  textAlign: 'center',
                }}
              >
                {stage.label}
              </Text>
            </View>
          );
        })}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  top: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 16 },
  track: { flexDirection: 'row', gap: 5, marginBottom: 14 },
  seg: { flex: 1, height: 9, borderRadius: 5 },
  stagesRow: { flexDirection: 'row', justifyContent: 'space-between' },
  stage: { alignItems: 'center', gap: 6, flex: 1 },
  // Fixed 9x9 hit area so the active stage's ring (a layout-neutral overlay,
  // like the source's box-shadow) never pushes its label down relative to
  // the other stages' plain dots.
  dotWrap: { width: 9, height: 9, alignItems: 'center', justifyContent: 'center', position: 'relative' },
  dot: { width: 9, height: 9, borderRadius: 4.5 },
  dotRing: { position: 'absolute', top: -4, left: -4, width: 17, height: 17, borderRadius: 8.5 },
});
