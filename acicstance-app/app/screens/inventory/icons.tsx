import React from 'react';
import Svg, { Circle, Line, Path, Polyline, Rect } from 'react-native-svg';
import { ChatIcon } from '../profile/icons';

/**
 * Ports `INV_ICON` (~line 3136 of INDEX.HTML) — the inventory category icon
 * set, kept as its own self-contained namespace exactly like the source
 * does (a standalone object, separate from each service's own embedded
 * `icon` string in `app/data/fixtures/services.ts`/`home/icons.tsx`, even
 * where a couple of shapes happen to look similar — e.g. `printer`/`droplet`/
 * `pencil`/`trophy` below are visually close to some SERVICE_ICONS entries
 * but are ported as independent glyphs here, matching the source's own
 * (seemingly intentional) duplication rather than coupling two unrelated
 * icon sets to a coincidental shape match). All default to `color="white"`
 * — every current use is the white-on-gradient `.inv-cat-icon` tile
 * (~line 3288); the `color` prop exists for Phase 10's differently-treated
 * reuses (`.inv-donated-tag`, `.inv-link-icon`).
 */
type InvIconProps = { color?: string; size?: number };

export function WifiIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M5 12.5a11 11 0 0114.08 0" />
      <Path d="M1.5 9a16 16 0 0121.1 0" />
      <Path d="M8.5 16.1a6 6 0 016.9 0" />
      <Circle cx={12} cy={20} r={1.1} fill={color} />
    </Svg>
  );
}

export function InvPrinterIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M6 9V2h12v7M6 18H4a2 2 0 01-2-2v-5a2 2 0 012-2h16a2 2 0 012 2v5a2 2 0 01-2 2h-2M6 14h12v8H6z" />
    </Svg>
  );
}

export function InvDropletIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M12 2s5 5.5 5 10a5 5 0 01-10 0c0-4.5 5-10 5-10z" />
    </Svg>
  );
}

export function ArchiveIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Polyline points="21 8 21 21 3 21 3 8" />
      <Rect x={1} y={3} width={22} height={5} />
      <Line x1={10} y1={12} x2={14} y2={12} />
    </Svg>
  );
}

export function InvPencilIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M12 20h9M16.5 3.5a2.1 2.1 0 013 3L7 19l-4 1 1-4z" />
    </Svg>
  );
}

/** Named `GiftBoxIcon` (not `GiftIcon`) — deliberately distinct from
 * Rewards' `GiftIcon` (`app/screens/rewards/icons.tsx`): the source itself
 * uses two DIFFERENT gift-shaped SVGs for these two contexts, not the same
 * icon twice. */
export function GiftBoxIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M20 12v9H4v-9" />
      <Path d="M2 7h20v5H2z" />
      <Path d="M12 22V7" />
      <Path d="M12 7H7.5a2.5 2.5 0 010-5C11 2 12 7 12 7z" />
      <Path d="M12 7h4.5a2.5 2.5 0 000-5C13 2 12 7 12 7z" />
    </Svg>
  );
}

export function InvBookIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M4 19.5A2.5 2.5 0 016.5 17H20V4H6.5A2.5 2.5 0 004 6.5v13z" />
      <Path d="M8 8h8M8 12h5" />
    </Svg>
  );
}

export function LayersIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M12 2 2 7l10 5 10-5-10-5z" />
      <Path d="M2 17l10 5 10-5" />
      <Path d="M2 12l10 5 10-5" />
    </Svg>
  );
}

export function CapIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M22 10L12 4 2 10l10 6 10-6z" />
      <Path d="M6 12v5c0 1.5 2.7 3 6 3s6-1.5 6-3v-5" />
    </Svg>
  );
}

export function InvTrophyIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M8 21h8M12 17v4M7 4h10v4a5 5 0 01-10 0V4z" />
      <Path d="M7 6H4a2 2 0 002 4M17 6h3a2 2 0 01-2 4" />
    </Svg>
  );
}

export function SimIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Rect x={7} y={2} width={10} height={16} rx={2} />
      <Path d="M9 6h6M9 9h6M9 12h3" />
    </Svg>
  );
}

/** Ported as its own glyph — close to, but not identical to, `SERVICE_ICONS.drrm`
 * (a solid dot vs a stroked tick mark), matching the source's own two
 * separately-authored shield paths. */
export function InvShieldIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M12 2l8 4v6c0 5-3.5 8.5-8 10-4.5-1.5-8-5-8-10V6l8-4z" />
      <Path d="M12 8v5" />
      <Circle cx={12} cy={16.3} r={0.1} fill={color} />
    </Svg>
  );
}

export function InvHeartIcon({ color = 'white', size = 19 }: InvIconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M20.8 4.6a5.5 5.5 0 00-7.8 0L12 5.6l-1-1a5.5 5.5 0 00-7.8 7.8l1 1L12 21l7.8-7.6 1-1a5.5 5.5 0 000-7.8z" />
    </Svg>
  );
}

/** The `.fb-routing` info-circle icon (~line 1573). */
export function InfoIcon({ color, size = 15 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2.2}>
      <Circle cx={12} cy={12} r={9} />
      <Line x1={12} y1={11} x2={12} y2={16} />
      <Line x1={12} y1={7.5} x2={12} y2={7.51} />
    </Svg>
  );
}

/** Maps `InventoryCategory['icon']` (the fixture's `icon` key) to its glyph —
 * mirrors the source's `INV_ICON[icon]` lookup (~line 3288). `chat` reuses
 * `ChatIcon` from `app/screens/profile/icons.tsx` (Phase 7) since that's the
 * exact same path as the source's own `INV_ICON.chat`, not a coincidental
 * shape match. */
export function invIcon(icon: string, color: string, size: number): React.ReactNode {
  switch (icon) {
    case 'wifi':
      return <WifiIcon color={color} size={size} />;
    case 'printer':
      return <InvPrinterIcon color={color} size={size} />;
    case 'droplet':
      return <InvDropletIcon color={color} size={size} />;
    case 'archive':
      return <ArchiveIcon color={color} size={size} />;
    case 'pencil':
      return <InvPencilIcon color={color} size={size} />;
    case 'gift':
      return <GiftBoxIcon color={color} size={size} />;
    case 'book':
      return <InvBookIcon color={color} size={size} />;
    case 'layers':
      return <LayersIcon color={color} size={size} />;
    case 'cap':
      return <CapIcon color={color} size={size} />;
    case 'trophy':
      return <InvTrophyIcon color={color} size={size} />;
    case 'sim':
      return <SimIcon color={color} size={size} />;
    case 'shield':
      return <InvShieldIcon color={color} size={size} />;
    case 'heart':
      return <InvHeartIcon color={color} size={size} />;
    case 'chat':
      return <ChatIcon color={color} size={size} />;
    default:
      return null;
  }
}
