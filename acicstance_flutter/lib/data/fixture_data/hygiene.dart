import '../../models/models.dart';

/// Ported verbatim from `hgItems` (INDEX.HTML ~line 2536-2543), via
/// acicstance-app's `app/data/fixtures/hygiene.ts`. Single flat list —
/// Hygiene Essentials Granting has no Granting/Borrowing tabs (unlike School
/// Supplies), it's purely a give-away flow, so every item uses the default
/// 'Add Item' / '✓ Added' verbs (no per-item action/addedLabel).
final List<ResourceItem> hgItems = [
  const ResourceItem(name: 'Sanitary Napkins', icon: 'pad', avail: 10),
  const ResourceItem(name: 'Soap', icon: 'soap', avail: 8),
  const ResourceItem(name: 'Alcohol / Sanitizer', icon: 'droplet', avail: 0),
  const ResourceItem(name: 'Tissue / Wet Wipes', icon: 'tissue', avail: 5),
  const ResourceItem(name: 'Face Masks', icon: 'mask', avail: 0),
  const ResourceItem(name: 'Toothbrush & Toothpaste', icon: 'toothbrush', avail: 3),
];
