import React from 'react';
import { Text } from 'react-native';
import { useTheme } from '../../theme';

/** Ports `.inv-proto-note` (~line 432) — the italic prototype disclaimer
 * repeated at the end of Inventory root, Category Detail, and Item Detail. */
export function ProtoNote() {
  const { colors, font, fontSize } = useTheme();
  return (
    <Text
      style={{
        fontFamily: font.interRegular,
        fontStyle: 'italic',
        fontSize: fontSize.sm,
        color: colors.textTertiary,
        textAlign: 'center',
        marginTop: 4,
      }}
    >
      Sample availability — updates in real time in the live system.
    </Text>
  );
}
