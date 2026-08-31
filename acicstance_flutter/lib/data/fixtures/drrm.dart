import '../../models/models.dart';

/// Ported verbatim from `drrmQuickActionsData` (INDEX.HTML ~line 2908-2912),
/// via acicstance-app's `app/data/fixtures/drrm.ts`. All three are explicit
/// prototype stubs — each tap shows "<label> — this screen isn't built yet."
/// (default toast type, ~line 2920). Migration.md is explicit: do not invent
/// destination screens for these.
final List<QuickActionItem> drrmQuickActionsData = [
  const QuickActionItem(label: 'Get Emergency Kit', icon: 'archive'),
  const QuickActionItem(label: 'View Evacuation Routes', icon: 'mapicon'),
  const QuickActionItem(label: 'Emergency Contacts', icon: 'phone'),
];

/// Ported verbatim from `drrmResources` (~line 2923-2935). A plain reference
/// grid — no quantities, no cart, not pressable (the source never attaches a
/// click handler to `.drrm-resource-chip`).
final List<DrrmResourceItem> drrmResources = [
  const DrrmResourceItem(name: 'Emergency Kits', icon: 'archive'),
  const DrrmResourceItem(name: 'First Aid Supplies', icon: 'medkit'),
  const DrrmResourceItem(name: 'Flashlights', icon: 'flashlight'),
  const DrrmResourceItem(name: 'Whistles', icon: 'whistle'),
  const DrrmResourceItem(name: 'Emergency Contact Sheets', icon: 'examdoc'),
  const DrrmResourceItem(name: 'Emergency Blankets', icon: 'blanket'),
  const DrrmResourceItem(name: 'Portable Chargers / Power Banks', icon: 'plug'),
  const DrrmResourceItem(name: 'Bottled Water', icon: 'bottle'),
  const DrrmResourceItem(name: 'Ropes / Whistles', icon: 'tape'),
  const DrrmResourceItem(name: 'Basic Medicine', icon: 'pill'),
  const DrrmResourceItem(name: 'Evacuation Route Maps', icon: 'mapicon'),
];
