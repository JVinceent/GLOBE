import React from 'react';
import { StyleSheet, View } from 'react-native';
import { useTheme } from '../../theme';
import { OptionTile } from './OptionTile';
import type { PrintTileOption } from '../../data/types';

interface TileGridProps<T extends PrintTileOption> {
  options: T[];
  selectedIndex: number;
  onSelect: (index: number) => void;
}

/** Ports `.redeem-grid`/`.print-tile-grid` (~line 585, 755) — a fixed
 * 2-column CSS Grid in the source; chunked into row-pairs here the same way
 * Rewards' `RedeemCard` (Phase 6) handles its own 2-up grid, since RN has no
 * CSS Grid. */
export function TileGrid<T extends PrintTileOption>({ options, selectedIndex, onSelect }: TileGridProps<T>) {
  const { spacing } = useTheme();

  return (
    <View>
      {chunkPairs(options).map((pair, i) => {
        const [first, second] = pair;
        const firstIndex = i * 2;
        return (
          <View key={first.name} style={[styles.row, i > 0 && { marginTop: spacing.md }]}>
            <View style={styles.tileWrap}>
              <OptionTile option={first} selected={selectedIndex === firstIndex} onPress={() => onSelect(firstIndex)} />
            </View>
            <View style={[styles.tileWrap, { marginLeft: spacing.md }]}>
              {second ? (
                <OptionTile option={second} selected={selectedIndex === firstIndex + 1} onPress={() => onSelect(firstIndex + 1)} />
              ) : null}
            </View>
          </View>
        );
      })}
    </View>
  );
}

function chunkPairs<T>(items: T[]): [T, T | undefined][] {
  const pairs: [T, T | undefined][] = [];
  for (let i = 0; i < items.length; i += 2) {
    pairs.push([items[i], items[i + 1]]);
  }
  return pairs;
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row' },
  tileWrap: { flex: 1 },
});
