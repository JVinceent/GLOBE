import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../theme';

interface StepperProps {
  value: number;
  onChange: (next: number) => void;
  min?: number;
  max?: number;
}

/** Ports `.stepper` — the quantity +/- control used by Free Printing (copies) and
 * School Supplies/Hygiene (per-item quantity). Both bounds disable their button
 * exactly like the source's `.stepper-btn:disabled`. */
export function Stepper({ value, onChange, min = 0, max = 99 }: StepperProps) {
  const { colors, font, fontSize } = useTheme();
  const atMin = value <= min;
  const atMax = value >= max;

  return (
    <View style={[styles.wrap, { backgroundColor: colors.surface }]}>
      <Pressable
        disabled={atMin}
        onPress={() => onChange(Math.max(min, value - 1))}
        style={[styles.btn, { backgroundColor: colors.surface2 }, atMin && styles.disabled]}
        accessibilityLabel="Decrease quantity"
      >
        <Text style={[styles.btnLabel, { color: colors.textPrimary, fontFamily: font.interBold }]}>−</Text>
      </Pressable>
      <Text style={{ minWidth: 20, textAlign: 'center', fontFamily: font.poppinsBold, fontSize: fontSize.lg, color: colors.textPrimary }}>
        {value}
      </Text>
      <Pressable
        disabled={atMax}
        onPress={() => onChange(Math.min(max, value + 1))}
        style={[styles.btn, { backgroundColor: colors.surface2 }, atMax && styles.disabled]}
        accessibilityLabel="Increase quantity"
      >
        <Text style={[styles.btnLabel, { color: colors.textPrimary, fontFamily: font.interBold }]}>+</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { flexDirection: 'row', alignItems: 'center', gap: 14, borderRadius: 999, padding: 6 },
  btn: { width: 30, height: 30, borderRadius: 15, alignItems: 'center', justifyContent: 'center' },
  btnLabel: { fontSize: 17, lineHeight: 17 },
  disabled: { opacity: 0.35 },
});
