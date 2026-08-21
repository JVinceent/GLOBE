import React from 'react';
import Svg, { Circle, Line, Path, Polyline, Rect } from 'react-native-svg';

/** Ports the Quick Access icons (~line 1086-1097 of INDEX.HTML). Always
 * `blueLight` regardless of theme, matching the source's `stroke="var(--blue-light)"`. */
export function quickAccessIcons(color: string): Record<'inventory' | 'rewardHistory' | 'faqs', React.ReactNode> {
  return {
    inventory: (
      <Svg width={27} height={27} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
        <Rect x={3} y={4} width={18} height={5} rx={1.5} />
        <Path d="M5 9v9a2 2 0 002 2h10a2 2 0 002-2V9" />
        <Path d="M10 13h4" />
      </Svg>
    ),
    rewardHistory: (
      <Svg width={27} height={27} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
        <Circle cx={12} cy={12} r={9} />
        <Polyline points="12 7 12 12 15.5 14" />
      </Svg>
    ),
    faqs: (
      <Svg width={27} height={27} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
        <Circle cx={12} cy={12} r={9} />
        <Path d="M9.1 9a3 3 0 015.8 1c0 2-2.9 2.3-2.9 4.2" />
        <Line x1={12} y1={17.5} x2={12} y2={17.5} />
      </Svg>
    ),
  };
}

/** Ports each service's icon (~line 1852-1878 of INDEX.HTML), always white
 * since every service icon sits on its own gradient tile. Keyed by
 * `Service.id` from app/data/fixtures/services.ts. */
export const SERVICE_ICONS: Record<string, React.ReactNode> = {
  printing: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M6 9V2h12v7M6 18H4a2 2 0 01-2-2v-5a2 2 0 012-2h16a2 2 0 012 2v5a2 2 0 01-2 2h-2M6 14h12v8H6z" />
    </Svg>
  ),
  schoolSupplies: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M12 20h9M16.5 3.5a2.1 2.1 0 013 3L7 19l-4 1 1-4z" />
    </Svg>
  ),
  hygiene: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M12 2s5 5.5 5 10a5 5 0 01-10 0c0-4.5 5-10 5-10z" />
    </Svg>
  ),
  reviewerHub: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 19.5A2.5 2.5 0 016.5 17H20V4H6.5A2.5 2.5 0 004 6.5v13z" />
      <Path d="M8 8h8M8 12h5" />
    </Svg>
  ),
  tutoring: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={9} cy={8} r={3} />
      <Circle cx={17} cy={8} r={3} />
      <Path d="M2 21c0-3.5 3-6 7-6s7 2.5 7 6M14 15c3.3 0 6 2.2 6 6" />
    </Svg>
  ),
  academicContest: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M8 21h8M12 17v4M7 4h10v4a5 5 0 01-10 0V4z" />
      <Path d="M7 6H4a2 2 0 002 4M17 6h3a2 2 0 01-2 4" />
    </Svg>
  ),
  drrm: (
    <Svg width={22} height={22} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M12 2l8 4v6c0 5-3.5 8.5-8 10-4.5-1.5-8-5-8-10V6z" />
      <Path d="M12 8v5M12 16.5h.01" />
    </Svg>
  ),
};

export function StarIcon({ color, size = 12 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill={color}>
      <Path d="M12 2l2.9 6.6 7.1.7-5.4 4.7 1.6 7-6.2-3.8L6 21l1.6-7L2.2 9.3l7.1-.7z" />
    </Svg>
  );
}

export function ChevronRightIcon({ color, size = 13 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2.5}>
      <Path d="M5 12h14M13 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
    </Svg>
  );
}
