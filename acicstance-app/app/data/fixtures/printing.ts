import type { PrintPaperType, PrintPriceModifier, PrintTileOption } from '../types';

/** Ported verbatim from `paperTypes` in INDEX.HTML (~line 2174). */
export const paperTypes: PrintPaperType[] = [
  { name: 'Long Bond Paper', size: '8.5×13', rate: 2.0 },
  { name: 'Short Bond Paper', size: '8.5×11', rate: 1.5 },
  { name: 'A4', size: '8.27×11.7', rate: 2.0 },
  { name: 'Legal', size: '8.5×14', rate: 2.5 },
];

/** Ported verbatim from `qualities` in INDEX.HTML (~line 2180). Index 2
 * (High Quality) is the source's default (`printState.qualityIdx = 2`). */
export const qualities: PrintPriceModifier[] = [
  { name: 'Draft', add: -0.5 },
  { name: 'Standard', add: 0 },
  { name: 'High Quality', add: 0.5 },
];

/** Ported verbatim from `arrangements` in INDEX.HTML (~line 2185). Neither
 * option changes price — both `add: 0` — matching the source exactly. */
export const arrangements: PrintPriceModifier[] = [
  { name: 'Grouped', add: 0 },
  { name: 'Collated', add: 0 },
];

/** Ported verbatim from `colorTypes` in INDEX.HTML (~line 2189). */
export const colorTypes: PrintPriceModifier[] = [
  { name: 'Color', add: 0 },
  { name: 'Black & White', add: -0.25 },
];

/** Ported verbatim from `pagesOptions` in INDEX.HTML (~line 2193). */
export const pagesOptions: PrintTileOption[] = [{ name: 'All Pages' }, { name: 'Custom Pages' }];
