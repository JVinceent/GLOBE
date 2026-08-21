import React from 'react';
import Svg, { Circle, Line, Path, Rect } from 'react-native-svg';

/** Ports the Profile screen's `.profile-row-icon`/`.profile-mini` glyphs
 * (~line 1219-1277 of INDEX.HTML) not already built elsewhere. Every icon
 * here is `width=17 height=17` (the `.profile-row-icon` glyph size) unless
 * given a custom `size`, `viewBox="0 0 24 24"`, `strokeWidth={2}` — matching
 * the source's `currentColor` convention via a `color` prop instead. */

/** History shortcut (`#profileToHistory`, ~line 1224) — a small archive box. */
export function HistoryIcon({ color, size = 20 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Rect x={3.5} y={7} width={17} height={13} rx={2} />
      <Path d="M8 7V5.5A2.5 2.5 0 0 1 10.5 3h3A2.5 2.5 0 0 1 16 5.5V7" />
      <Path d="M3.5 11.5h17" />
    </Svg>
  );
}

/** "Personal details" row icon (~line 1233). */
export function PersonIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Circle cx={12} cy={8} r={4} />
      <Path d="M4 21c0-4 3.5-7 8-7s8 3 8 7" />
    </Svg>
  );
}

/** "Linked accounts" row icon (~line 1238). */
export function LinkedAccountsIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Rect x={3} y={8} width={9} height={9} rx={2.5} />
      <Rect x={12} y={7} width={9} height={9} rx={2.5} />
    </Svg>
  );
}

/** "Feedback & Referral" row icon (~line 1247) — same chat-bubble path as
 * the source's `INV_ICON.chat` (Phase 9 scope, not yet ported there). */
export function ChatIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M21 11.5a8.38 8.38 0 01-.9 3.8 8.5 8.5 0 01-7.6 4.7 8.38 8.38 0 01-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 01-.9-3.8 8.5 8.5 0 014.7-7.6 8.38 8.38 0 013.8-.9h.5a8.48 8.48 0 018 8v.5z" />
    </Svg>
  );
}

/** "Dark mode" row icon (~line 1256). */
export function MoonIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a6.6 6.6 0 0 0 10.5 10.5Z" />
    </Svg>
  );
}

/** "Push notifications" row icon (~line 1264). */
export function BellIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M18 8a6 6 0 0 0-12 0c0 4.5-2 6-2 6h16s-2-1.5-2-6" />
      <Path d="M10.3 20a1.8 1.8 0 0 0 3.4 0" />
    </Svg>
  );
}

/** "Language" row icon (~line 1272). */
export function GlobeIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Circle cx={12} cy={12} r={8.5} />
      <Path d="M12 3.5c2.4 2.3 3.7 5.3 3.7 8.5s-1.3 6.2-3.7 8.5c-2.4-2.3-3.7-5.3-3.7-8.5S9.6 5.8 12 3.5Z" />
      <Line x1={3.5} y1={12} x2={20.5} y2={12} />
    </Svg>
  );
}

/** "Log out" row icon (~line 1277). */
export function LogoutIcon({ color, size = 17 }: { color: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth={2}>
      <Path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
      <Path d="M16 17l5-5-5-5" />
      <Path d="M21 12H9" />
    </Svg>
  );
}
