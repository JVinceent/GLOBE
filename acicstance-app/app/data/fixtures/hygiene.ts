import type { ResourceItem } from '../types';

/**
 * Ported verbatim from `hgItems` (INDEX.HTML ~line 2536-2543). Single flat
 * list — Hygiene Essentials Granting has no Granting/Borrowing tabs (unlike
 * School Supplies), it's purely a give-away flow, so every item uses the
 * default 'Add Item' / '✓ Added' verbs (no per-item `action`/`addedLabel`).
 */
export const hgItems: ResourceItem[] = [
  { name: 'Sanitary Napkins', icon: 'pad', avail: 10 },
  { name: 'Soap', icon: 'soap', avail: 8 },
  { name: 'Alcohol / Sanitizer', icon: 'droplet', avail: 0 },
  { name: 'Tissue / Wet Wipes', icon: 'tissue', avail: 5 },
  { name: 'Face Masks', icon: 'mask', avail: 0 },
  { name: 'Toothbrush & Toothpaste', icon: 'toothbrush', avail: 3 },
];
