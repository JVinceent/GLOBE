import React from 'react';
import Svg, { Path, Rect } from 'react-native-svg';

interface IconProps {
  color: string;
  size?: number;
}

/** Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
 * by `acsItems` (~line 2856-2863) plus the promo callout's megaphone —
 * scoped to this screen the same incremental way every other icon set in
 * this migration has been. */
function TicketIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={6} width={18} height={12} rx={2} />
      <Path d="M9 6v12" strokeDasharray="2 3" />
    </Svg>
  );
}
function BusIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={7} width={18} height={9} rx={2} />
      <Path d="M3 12h18" />
      <Path d="M7.5 17.5a1.5 1.5 0 100-3 1.5 1.5 0 000 3zM16.5 17.5a1.5 1.5 0 100-3 1.5 1.5 0 000 3z" />
    </Svg>
  );
}
function PrinterIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M6 9V2h12v7M6 18H4a2 2 0 01-2-2v-5a2 2 0 012-2h16a2 2 0 012 2v5a2 2 0 01-2 2h-2M6 14h12v8H6z" />
    </Svg>
  );
}
function MugIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 3h16l-1.5 12a3 3 0 01-3 2.5H8.5a3 3 0 01-3-2.5L4 3z" />
      <Path d="M8 21h8" />
    </Svg>
  );
}
function ShirtIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M8 3l4 2 4-2 4 4-3 3v11H7V10L4 7z" />
    </Svg>
  );
}
export function MegaphoneIcon({ color, size = 18 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M3 10v3a1 1 0 001 1h1l5 4V5L5 9H4a1 1 0 00-1 1z" />
      <Path d="M14 8a3.5 3.5 0 010 6" />
      <Path d="M17 5.5a7 7 0 010 11" />
    </Svg>
  );
}

const ICONS: Record<string, (props: IconProps) => React.ReactElement> = {
  ticket: TicketIcon,
  bus: BusIcon,
  printer: PrinterIcon,
  mug: MugIcon,
  shirt: ShirtIcon,
  megaphone: MegaphoneIcon,
};

/** Ports `ssSvg(key)` (~line 2349) — looks up a support item's icon by key. */
export function supportIcon(icon: string, color: string, size = 22): React.ReactNode {
  const Cmp = ICONS[icon];
  return Cmp ? <Cmp color={color} size={size} /> : null;
}
