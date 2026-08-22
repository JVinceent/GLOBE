import React from 'react';
import Svg, { Circle, Path, Polyline, Rect } from 'react-native-svg';

interface IconProps {
  color: string;
  size?: number;
}

/** Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
 * by `drrmQuickActionsData`/`drrmResources` (~line 2908-2935) — scoped to
 * this screen the same incremental way every other icon set in this
 * migration has been. `archive` and `mapicon` are each used twice (once in
 * Quick Actions, once in the resource grid) — a single lookup table covers
 * both call sites. */
function ArchiveIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Polyline points="21 8 21 21 3 21 3 8" />
      <Rect x={1} y={3} width={22} height={5} />
      <Path d="M10 12h4" />
    </Svg>
  );
}
function MapIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M9 20l-5-2V4l5 2 6-2 5 2v14l-5-2-6 2z" />
      <Path d="M9 6v14M15 4v14" />
    </Svg>
  );
}
function PhoneIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M22 16.9v3a2 2 0 01-2.2 2 19.8 19.8 0 01-8.6-3.1 19.5 19.5 0 01-6-6A19.8 19.8 0 012.1 4.2 2 2 0 014.1 2h3a2 2 0 012 1.7c.1 1 .3 2 .6 2.9a2 2 0 01-.5 2.1L8 9.9a16 16 0 006 6l1.2-1.2a2 2 0 012.1-.5c.9.3 1.9.5 2.9.6a2 2 0 011.8 2.1z" />
    </Svg>
  );
}
function MedkitIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={3} width={18} height={18} rx={3} />
      <Path d="M12 8v8M8 12h8" />
    </Svg>
  );
}
function FlashlightIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={9} y={9} width={6} height={11} rx={1} />
      <Path d="M9 9l1.5-4h3L15 9" />
      <Path d="M12 2v3" />
    </Svg>
  );
}
function WhistleIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={9} cy={14} r={5} />
      <Path d="M14 14h6l2-3" />
      <Circle cx={9} cy={14} r={1.4} fill={color} />
    </Svg>
  );
}
function ExamDocIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M6 2h9l5 5v15H6z" />
      <Path d="M15 2v5h5" />
      <Path d="M9 13l2 2 4-4" />
    </Svg>
  );
}
function BlanketIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={6} width={18} height={14} rx={2} />
      <Path d="M3 11h18M8 6v5M14 6v5" />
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
function BottleIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M10 2h4v3l2 2v13a1 1 0 01-1 1H9a1 1 0 01-1-1V7l2-2z" />
      <Path d="M9 12h6" />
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
function PillIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={4} y={9} width={16} height={6} rx={3} />
      <Path d="M12 9v6" />
    </Svg>
  );
}

const ICONS: Record<string, (props: IconProps) => React.ReactElement> = {
  archive: ArchiveIcon,
  mapicon: MapIcon,
  phone: PhoneIcon,
  medkit: MedkitIcon,
  flashlight: FlashlightIcon,
  whistle: WhistleIcon,
  examdoc: ExamDocIcon,
  blanket: BlanketIcon,
  plug: PlugIcon,
  bottle: BottleIcon,
  tape: TapeIcon,
  pill: PillIcon,
};

/** Ports `ssSvg(key)` (~line 2349) / the inline `SS_ICON[qa.icon]` usage
 * (~line 2915) — looks up a DRRM quick-action or resource icon by key. */
export function drrmIcon(icon: string, color: string, size = 22): React.ReactNode {
  const Cmp = ICONS[icon];
  return Cmp ? <Cmp color={color} size={size} /> : null;
}
