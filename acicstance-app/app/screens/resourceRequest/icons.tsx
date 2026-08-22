import React from 'react';
import Svg, { Circle, Path, Rect } from 'react-native-svg';

interface IconProps {
  color: string;
  size?: number;
}

/**
 * Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
 * by Phase 13's `hgItems`/`rhItems` fixtures — 12 of the source's ~30 keys,
 * grown the same incremental, phase-scoped way `app/screens/inventory/
 * icons.tsx` (Phase 9) and `app/screens/schoolSupplies/icons.tsx` (Phase 12)
 * did. `droplet` duplicates School Supplies' copy (Glue vs Alcohol/
 * Sanitizer use the same source glyph) — redefined locally here rather than
 * cross-imported, matching those phases' own precedent of self-contained,
 * per-screen-group icon files.
 */
function PadIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={7} y={3} width={10} height={18} rx={5} />
    </Svg>
  );
}
function SoapIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={4} y={7} width={16} height={11} rx={5} />
      <Circle cx={12} cy={12.5} r={1} fill={color} />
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
function TissueIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={9} width={18} height={10} rx={2} />
      <Path d="M8 9c1-3.5 2.5-5 4-5s3 1.5 4 5" />
    </Svg>
  );
}
function MaskIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 9c2.5-1.5 5.5-2 8-2s5.5.5 8 2v4c0 3.8-4.2 7-8 7s-8-3.2-8-7V9z" />
      <Path d="M4 12.5h16" />
    </Svg>
  );
}
function ToothbrushIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 20l5-5" />
      <Path d="M9 15L18.5 5.5a2.1 2.1 0 013 3L12 18z" />
      <Path d="M14.5 8L17 10.5" />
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
function ExamDocIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M6 2h9l5 5v15H6z" />
      <Path d="M15 2v5h5" />
      <Path d="M9 13l2 2 4-4" />
    </Svg>
  );
}
function OpenBookIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M2 5c3-1.5 6-1.5 9 0v14c-3-1.5-6-1.5-9 0z" />
      <Path d="M22 5c-3-1.5-6-1.5-9 0v14c3-1.5 6-1.5 9 0z" />
    </Svg>
  );
}
function LibraryShelfIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Rect x={3} y={16} width={18} height={4} rx={1} />
      <Rect x={4} y={11} width={16} height={4} rx={1} />
      <Rect x={5} y={6} width={14} height={4} rx={1} />
    </Svg>
  );
}
function StackedFilesIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Path d="M4 7l8-4 8 4-8 4-8-4z" />
      <Path d="M4 12l8 4 8-4M4 17l8 4 8-4" />
    </Svg>
  );
}
function PlayCircleIcon({ color, size = 22 }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round">
      <Circle cx={12} cy={12} r={9} />
      <Path d="M10 8l6 4-6 4z" />
    </Svg>
  );
}

const ICONS: Record<string, (props: IconProps) => React.ReactElement> = {
  pad: PadIcon,
  soap: SoapIcon,
  droplet: DropletIcon,
  tissue: TissueIcon,
  mask: MaskIcon,
  toothbrush: ToothbrushIcon,
  book: BookIcon,
  examdoc: ExamDocIcon,
  openbook: OpenBookIcon,
  libraryshelf: LibraryShelfIcon,
  stackedfiles: StackedFilesIcon,
  playcircle: PlayCircleIcon,
};

/** Ports `ssSvg(key)` (~line 2349) — looks up a resource item's icon by key. */
export function resourceIcon(icon: string, color: string, size = 22): React.ReactNode {
  const Cmp = ICONS[icon];
  return Cmp ? <Cmp color={color} size={size} /> : null;
}
