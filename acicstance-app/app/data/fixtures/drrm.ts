import type { QuickActionItem, DrrmResourceItem } from '../types';

/**
 * Ported verbatim from `drrmQuickActionsData` (INDEX.HTML ~line 2908-2912).
 * All three are explicit prototype stubs — each tap shows "<label> — this
 * screen isn't built yet." (default toast type, ~line 2920). Migration.md is
 * explicit: do not invent destination screens for these.
 */
export const drrmQuickActionsData: QuickActionItem[] = [
  { label: 'Get Emergency Kit', icon: 'archive' },
  { label: 'View Evacuation Routes', icon: 'mapicon' },
  { label: 'Emergency Contacts', icon: 'phone' },
];

/**
 * Ported verbatim from `drrmResources` (~line 2923-2935). A plain reference
 * grid — no quantities, no cart, not pressable (the source never attaches a
 * click handler to `.drrm-resource-chip`).
 */
export const drrmResources: DrrmResourceItem[] = [
  { name: 'Emergency Kits', icon: 'archive' },
  { name: 'First Aid Supplies', icon: 'medkit' },
  { name: 'Flashlights', icon: 'flashlight' },
  { name: 'Whistles', icon: 'whistle' },
  { name: 'Emergency Contact Sheets', icon: 'examdoc' },
  { name: 'Emergency Blankets', icon: 'blanket' },
  { name: 'Portable Chargers / Power Banks', icon: 'plug' },
  { name: 'Bottled Water', icon: 'bottle' },
  { name: 'Ropes / Whistles', icon: 'tape' },
  { name: 'Basic Medicine', icon: 'pill' },
  { name: 'Evacuation Route Maps', icon: 'mapicon' },
];
