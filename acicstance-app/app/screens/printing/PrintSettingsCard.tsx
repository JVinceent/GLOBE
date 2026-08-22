import React, { useEffect, useRef, useState } from 'react';
import { LayoutChangeEvent, StyleSheet, Text, TextInput, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { Card } from '../../components/Card';
import { IconButton } from '../../components/IconButton';
import { Button } from '../../components/Button';
import { Stepper } from '../../components/Stepper';
import { TileGrid } from './TileGrid';
import { PaperPreview } from './PaperPreview';
import { paperTypes, colorTypes, qualities, arrangements, pagesOptions } from '../../data/fixtures/printing';

export interface PrintState {
  paperIdx: number;
  colorIdx: number;
  qualityIdx: number;
  arrangeIdx: number;
  pagesIdx: number;
  customPages: string;
  copies: number;
}

interface PrintSettingsCardProps {
  state: PrintState;
  onChange: (patch: Partial<PrintState>) => void;
}

/** Ports `.print-settings-card` (~line 1354) — the whole print-settings
 * editor: a compact summary by default, or the full set of option tile
 * grids when expanded via the pencil toggle. Mirrors the source's "two
 * mutually-exclusive states... the pencil toggles either way; Save Settings
 * only ever closes" comment (~line 2246) exactly. */
export function PrintSettingsCard({ state, onChange }: PrintSettingsCardProps) {
  const { colors, spacing, font, fontSize } = useTheme();
  const [editing, setEditing] = useState(false);
  const customPagesRef = useRef<TextInput>(null);
  const height = useSharedValue(0);
  const measured = useSharedValue(0);

  const onEditorLayout = (e: LayoutChangeEvent) => {
    measured.value = e.nativeEvent.layout.height;
  };

  const setOpen = (open: boolean) => {
    setEditing(open);
    height.value = withTiming(open ? measured.value : 0, { duration: 400, easing: Easing.out(Easing.cubic) });
  };

  const heightStyle = useAnimatedStyle(() => ({ height: height.value }));

  const pagesValue = state.pagesIdx === 1 ? state.customPages.trim() || 'Custom Pages' : 'All Pages';
  const summaryRows: [string, string][] = [
    ['Paper type', paperTypes[state.paperIdx].name],
    ['Color type', colorTypes[state.colorIdx].name],
    ['Print quality', qualities[state.qualityIdx].name],
    ['Page arrangement', arrangements[state.arrangeIdx].name],
    ['Pages to print', pagesValue],
    ['Copies', String(state.copies)],
  ];

  // Mirrors the source's `justSwitchedToCustom` check (~line 2216) — but
  // deferred to an effect, since the custom-pages TextInput only mounts
  // once `pagesIdx` actually becomes 1; calling `.focus()` synchronously
  // right after `onChange` would race React's render (the ref is still
  // null/stale at that point).
  const prevPagesIdx = useRef(state.pagesIdx);
  useEffect(() => {
    if (state.pagesIdx === 1 && prevPagesIdx.current !== 1) {
      customPagesRef.current?.focus();
    }
    prevPagesIdx.current = state.pagesIdx;
  }, [state.pagesIdx]);

  return (
    <Card radius="md">
      <View style={styles.head}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
          Print Settings
        </Text>
        <IconButton shape="tile" size={30} active={editing} onPress={() => setOpen(!editing)} accessibilityLabel="Edit print settings">
          <Svg width={15} height={15} viewBox="0 0 24 24" fill="none" stroke={editing ? '#fff' : colors.blueLight} strokeWidth={2.2}>
            <Path d="M12 20h9" strokeLinecap="round" strokeLinejoin="round" />
            <Path d="M16.5 3.5a2.1 2.1 0 013 3L7 19l-4 1 1-4z" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </IconButton>
      </View>

      {!editing ? (
        <View style={{ marginTop: spacing.md }}>
          {summaryRows.map(([k, v], i) => (
            <View
              key={k}
              style={[
                styles.summaryRow,
                { paddingVertical: spacing.sm },
                i < summaryRows.length - 1 && { borderBottomWidth: 1, borderBottomColor: colors.border },
              ]}
            >
              <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textTertiary }}>{k}</Text>
              <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textPrimary, fontWeight: '700' }}>
                {v}
              </Text>
            </View>
          ))}
        </View>
      ) : null}

      <Animated.View style={[styles.editorClip, heightStyle]}>
        <View onLayout={onEditorLayout} style={[styles.editorInner, { marginTop: spacing.xl, gap: spacing.xl }]}>
          <View style={{ gap: spacing.sm }}>
            <Text style={[styles.label, { color: colors.textTertiary }]}>Paper type</Text>
            <View style={[styles.paperLayout, { gap: spacing.lg }]}>
              <PaperPreview label={paperTypes[state.paperIdx].size} />
              <View style={styles.flexFill}>
                <TileGrid options={paperTypes} selectedIndex={state.paperIdx} onSelect={(i) => onChange({ paperIdx: i })} />
              </View>
            </View>
          </View>

          <View style={{ gap: spacing.sm }}>
            <Text style={[styles.label, { color: colors.textTertiary }]}>Color type</Text>
            <TileGrid options={colorTypes} selectedIndex={state.colorIdx} onSelect={(i) => onChange({ colorIdx: i })} />
          </View>

          <View style={{ gap: spacing.sm }}>
            <Text style={[styles.label, { color: colors.textTertiary }]}>Print quality</Text>
            <TileGrid options={qualities} selectedIndex={state.qualityIdx} onSelect={(i) => onChange({ qualityIdx: i })} />
          </View>

          <View style={{ gap: spacing.sm }}>
            <Text style={[styles.label, { color: colors.textTertiary }]}>Page arrangement</Text>
            <TileGrid options={arrangements} selectedIndex={state.arrangeIdx} onSelect={(i) => onChange({ arrangeIdx: i })} />
          </View>

          <View style={{ gap: spacing.sm }}>
            <Text style={[styles.label, { color: colors.textTertiary }]}>Pages to print</Text>
            <TileGrid options={pagesOptions} selectedIndex={state.pagesIdx} onSelect={(i) => onChange({ pagesIdx: i })} />
            {state.pagesIdx === 1 ? (
              <TextInput
                ref={customPagesRef}
                value={state.customPages}
                onChangeText={(v) => onChange({ customPages: v })}
                placeholder="e.g. 1-3, 5, 8-10"
                placeholderTextColor={colors.textTertiary}
                style={[
                  styles.input,
                  { borderColor: colors.border, backgroundColor: colors.surface2, color: colors.textPrimary, fontFamily: font.interRegular },
                ]}
              />
            ) : null}
          </View>

          <View style={styles.copiesRow}>
            <Text style={[styles.label, { color: colors.textTertiary, marginBottom: 0 }]}>Copies</Text>
            <Stepper value={state.copies} onChange={(n) => onChange({ copies: n })} min={1} max={50} />
          </View>

          <Button label="Save Settings" onPress={() => setOpen(false)} />
        </View>
      </Animated.View>
    </Card>
  );
}

const styles = StyleSheet.create({
  head: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  summaryRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 10 },
  editorClip: { overflow: 'hidden' },
  editorInner: { position: 'absolute', left: 0, right: 0, top: 0 },
  label: { fontSize: 10.5, fontWeight: '700', textTransform: 'uppercase', letterSpacing: 1 },
  paperLayout: { flexDirection: 'row', alignItems: 'stretch' },
  flexFill: { flex: 1 },
  copiesRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  input: { borderWidth: 1, borderRadius: 10, paddingVertical: 12, paddingHorizontal: 14, fontSize: 13, marginTop: 8 },
});
