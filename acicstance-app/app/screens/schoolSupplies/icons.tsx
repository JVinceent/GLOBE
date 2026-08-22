import React from 'react';
import Svg, { Circle, Path, Rect } from 'react-native-svg';

interface IconProps {
  color: string;
  size?: number;
}

/**
 * Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used by
 * Phase 12's `ssGrantingItems`/`ssBorrowingItems` fixtures — 15 of the
 * source's ~30 keys. The rest of `SS_ICON` (soap, tissue, mask, etc.) belongs
 * to Hygiene/Reviewer Hub/Academic Contest/DRRM item data that later phases
 * own; adding those keys here now would be inventing ahead of scope, so this
 * file grows the same way `app/screens/inventory/icons.tsx` did in Phase 9 —
 * one phase's worth of keys at a time.
 */
function PenIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M12 20h9M16.5 3.5a2.1 2.1 0 013 3L7 19l-4 1 1-4z" />
    </Svg>
  );
}
function BookIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 19.5A2.5 2.5 0 016.5 17H20V4H6.5A2.5 2.5 0 004 6.5v13z" />
      <Path d="M8 8h8M8 12h5" />
    </Svg>
  );
}
function FolderIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M3 7a2 2 0 012-2h4l2 2h8a2 2 0 012 2v9a2 2 0 01-2 2H5a2 2 0 01-2-2V7z" />
    </Svg>
  );
}
function EnvelopeIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={5} width={18} height={14} rx={2} />
      <Path d="M3 7l9 6 9-6" />
    </Svg>
  );
}
function DropletIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M12 2s5 5.5 5 10a5 5 0 01-10 0c0-4.5 5-10 5-10z" />
    </Svg>
  );
}
function ScissorsIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={6} cy={6} r={3} />
      <Circle cx={6} cy={18} r={3} />
      <Path d="M8.5 8.5L20 20M20 4L8.5 15.5" />
    </Svg>
  );
}
function TapeIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={12} cy={12} r={8} />
      <Circle cx={12} cy={12} r={3} />
    </Svg>
  );
}
function CardsIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={6} width={13} height={9} rx={1.5} />
      <Rect x={8} y={10} width={13} height={9} rx={1.5} />
    </Svg>
  );
}
function CalculatorIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={5} y={2} width={14} height={20} rx={2} />
      <Path d="M9 6h6M9 11h.01M12 11h.01M15 11h.01M9 15h.01M12 15h.01" />
    </Svg>
  );
}
function RulerIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M3 17L17 3l4 4L7 21l-4-4z" />
      <Path d="M13 7l2 2M10 10l2 2M7 13l2 2" />
    </Svg>
  );
}
function CompassIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={12} cy={5} r={1.6} />
      <Path d="M12 6.5L6 20h12L12 6.5z" />
    </Svg>
  );
}
function BagIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M6 8h12l1 12H5z" />
      <Path d="M9 8V6a3 3 0 016 0v2" />
    </Svg>
  );
}
function UmbrellaIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M3 12a9 9 0 0118 0z" />
      <Path d="M12 12v7a2 2 0 01-3 1.7" />
      <Path d="M12 3v2" />
    </Svg>
  );
}
function PlugIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M8 3v4M16 3v4M6 7h12l-1 6a5 5 0 01-5 5v0a5 5 0 01-5-5L6 7z" />
      <Path d="M12 18v4" />
    </Svg>
  );
}
function StaplerIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M3 17h18l-2-8H5z" />
      <Path d="M4 17v3h16v-3" />
      <Path d="M9 9V6a2 2 0 012-2h2a2 2 0 012 2v3" />
    </Svg>
  );
}

/** `.ss-mode-card`'s Borrowing glyph (~line 1438) — a box, distinct from any
 * `SS_ICON` key so it lives here rather than in the lookup table below. */
export function BorrowBoxIcon({ color, size = 24 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={4} width={18} height={5} rx={1.5} />
      <Path d="M5 9v9a2 2 0 002 2h10a2 2 0 002-2V9" />
      <Path d="M10 13h4" />
    </Svg>
  );
}

const ICONS: Record<string, (props: IconProps) => React.ReactElement> = {
  pen: PenIcon,
  book: BookIcon,
  folder: FolderIcon,
  envelope: EnvelopeIcon,
  droplet: DropletIcon,
  scissors: ScissorsIcon,
  tape: TapeIcon,
  cards: CardsIcon,
  calculator: CalculatorIcon,
  ruler: RulerIcon,
  compass: CompassIcon,
  bag: BagIcon,
  umbrella: UmbrellaIcon,
  plug: PlugIcon,
  stapler: StaplerIcon,
};

/** Ports `ssSvg(key)` (~line 2349) — looks up a School Supplies item's icon by key. */
export function ssIcon(icon: string, color: string, size = 22): React.ReactNode {
  const Cmp = ICONS[icon];
  return Cmp ? <Cmp color={color} size={size} /> : null;
}
