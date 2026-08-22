import type { SchoolSupplyItem } from '../types';

/**
 * Ported verbatim from `ssGrantingItems`/`ssBorrowingItems`/`SS_LOW_STOCK`
 * (INDEX.HTML ~line 2351-2372). Two entirely separate item lists — Granting
 * items are given away outright (no return leg), Borrowing items are loaned
 * and expected back. `avail: 0` is the source's out-of-stock marker.
 */
export const ssGrantingItems: SchoolSupplyItem[] = [
  { name: 'Ballpen', icon: 'pen', avail: 30 },
  { name: 'Pencil', icon: 'pen', avail: 25 },
  { name: 'Notebook', icon: 'book', avail: 12 },
  { name: 'Folder', icon: 'folder', avail: 0 },
  { name: 'Envelope', icon: 'envelope', avail: 18 },
  { name: 'Glue', icon: 'droplet', avail: 4 },
  { name: 'Scissors', icon: 'scissors', avail: 2 },
  { name: 'Correction Tape', icon: 'tape', avail: 0 },
  { name: 'Index Cards', icon: 'cards', avail: 40 },
];

export const ssBorrowingItems: SchoolSupplyItem[] = [
  { name: 'Calculator', icon: 'calculator', avail: 5 },
  { name: 'Ruler', icon: 'ruler', avail: 6 },
  { name: 'Drafting / Drawing Tools', icon: 'compass', avail: 4 },
  { name: 'Extra Bag', icon: 'bag', avail: 0 },
  { name: 'Umbrella', icon: 'umbrella', avail: 4 },
  { name: 'Charger / Cable', icon: 'plug', avail: 3 },
  { name: 'Stapler', icon: 'stapler', avail: 2 },
];

/** Items at or below this available count show the "Low stock" attention state. */
export const SS_LOW_STOCK = 3;
