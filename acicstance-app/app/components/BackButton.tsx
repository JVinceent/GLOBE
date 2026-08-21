import React from 'react';
import Svg, { Path } from 'react-native-svg';
import { useTheme } from '../theme';
import { IconButton } from './IconButton';

interface BackButtonProps {
  onPress?: () => void;
  accessibilityLabel?: string;
}

/** Ports `.fb-back` — the chevron-left circular button used at the top of every
 * drill-down screen (Feedback, Printing, Inventory, Category/Item Detail, ...). */
export function BackButton({ onPress, accessibilityLabel = 'Back' }: BackButtonProps) {
  const { colors } = useTheme();
  return (
    <IconButton onPress={onPress} accessibilityLabel={accessibilityLabel}>
      <Svg width={19} height={19} viewBox="0 0 24 24" fill="none" stroke={colors.textPrimary} strokeWidth={2.3}>
        <Path d="M15 6l-6 6 6 6" strokeLinecap="round" strokeLinejoin="round" />
      </Svg>
    </IconButton>
  );
}
