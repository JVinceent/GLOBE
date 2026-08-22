import type { ResourceItem } from '../types';

/**
 * Ported verbatim from `rhItems` (INDEX.HTML ~line 2697-2704). Unlike School
 * Supplies/Hygiene, Reviewer Hub isn't purely a granting flow — each resource
 * carries its own action verb: 'Borrow' for physical materials ('✓
 * Borrowed' once added), 'Receive' for the one digital item, Recorded
 * Lecture Access Codes / Links ('✓ Received' once added). Sample
 * availability — the source doesn't define real numbers for these specific
 * resources yet either.
 */
export const rhItems: ResourceItem[] = [
  { name: 'Subject Reviewers', icon: 'book', avail: 12, action: 'Borrow', addedLabel: '✓ Borrowed' },
  { name: 'Past Exams', icon: 'examdoc', avail: 8, action: 'Borrow', addedLabel: '✓ Borrowed' },
  { name: 'Study Guides', icon: 'openbook', avail: 6, action: 'Borrow', addedLabel: '✓ Borrowed' },
  { name: 'Reference Materials', icon: 'libraryshelf', avail: 4, action: 'Borrow', addedLabel: '✓ Borrowed' },
  { name: 'Modules', icon: 'stackedfiles', avail: 0, action: 'Borrow', addedLabel: '✓ Borrowed' },
  { name: 'Recorded Lecture Access Codes / Links', icon: 'playcircle', avail: 3, action: 'Receive', addedLabel: '✓ Received' },
];
