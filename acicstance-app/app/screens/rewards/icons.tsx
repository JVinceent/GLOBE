import React from 'react';
import Svg, { Path, Rect } from 'react-native-svg';

/** Ports the gift/redeem icon reused by `#redeemPointsBtn` (~line 1182 of
 * INDEX.HTML) — always white, matching the source's hardcoded `stroke="white"`
 * (it always sits on the brand-blue gradient button, unlike the same glyph on
 * `.profile-promo-icon` which uses `currentColor`). */
export function GiftIcon({ size = 16 }: { size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2}>
      <Rect x={3} y={8} width={18} height={13} rx={1} />
      <Path d="M12 8v13M3 12h18" />
      <Path d="M12 8c-2 0-3.5-1-3.5-2.5S9.5 3 11 3.5 12 6 12 8zM12 8c2 0 3.5-1 3.5-2.5S13.5 3 12 3.5 12 6 12 8z" />
    </Svg>
  );
}
