import '../../models/models.dart';

/// Ported verbatim from acicstance-app's `app/data/fixtures/printing.ts`.

/// Ported verbatim from `paperTypes` in INDEX.HTML (~line 2174).
final List<PrintPaperType> paperTypes = [
  const PrintPaperType(name: 'Long Bond Paper', size: '8.5×13', rate: 2.0),
  const PrintPaperType(name: 'Short Bond Paper', size: '8.5×11', rate: 1.5),
  const PrintPaperType(name: 'A4', size: '8.27×11.7', rate: 2.0),
  const PrintPaperType(name: 'Legal', size: '8.5×14', rate: 2.5),
];

/// Ported verbatim from `qualities` in INDEX.HTML (~line 2180). Index 2
/// (High Quality) is the source's default (`printState.qualityIdx = 2`).
final List<PrintPriceModifier> qualities = [
  const PrintPriceModifier(name: 'Draft', add: -0.5),
  const PrintPriceModifier(name: 'Standard', add: 0),
  const PrintPriceModifier(name: 'High Quality', add: 0.5),
];

/// Ported verbatim from `arrangements` in INDEX.HTML (~line 2185). Neither
/// option changes price — both `add: 0` — matching the source exactly.
final List<PrintPriceModifier> arrangements = [
  const PrintPriceModifier(name: 'Grouped', add: 0),
  const PrintPriceModifier(name: 'Collated', add: 0),
];

/// Ported verbatim from `colorTypes` in INDEX.HTML (~line 2189).
final List<PrintPriceModifier> colorTypes = [
  const PrintPriceModifier(name: 'Color', add: 0),
  const PrintPriceModifier(name: 'Black & White', add: -0.25),
];

/// Ported verbatim from `pagesOptions` in INDEX.HTML (~line 2193).
final List<PrintTileOption> pagesOptions = [
  const PrintTileOption(name: 'All Pages'),
  const PrintTileOption(name: 'Custom Pages'),
];
