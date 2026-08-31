import '../../models/models.dart';

/// Ported verbatim from `ssGrantingItems`/`ssBorrowingItems`/`SS_LOW_STOCK`
/// (INDEX.HTML ~line 2351-2372), via acicstance-app's
/// `app/data/fixtures/schoolSupplies.ts`. Two entirely separate item lists —
/// Granting items are given away outright (no return leg), Borrowing items
/// are loaned and expected back. `avail: 0` is the source's out-of-stock
/// marker.
final List<SchoolSupplyItem> ssGrantingItems = [
  const SchoolSupplyItem(name: 'Ballpen', icon: 'pen', avail: 30),
  const SchoolSupplyItem(name: 'Pencil', icon: 'pen', avail: 25),
  const SchoolSupplyItem(name: 'Notebook', icon: 'book', avail: 12),
  const SchoolSupplyItem(name: 'Folder', icon: 'folder', avail: 0),
  const SchoolSupplyItem(name: 'Envelope', icon: 'envelope', avail: 18),
  const SchoolSupplyItem(name: 'Glue', icon: 'droplet', avail: 4),
  const SchoolSupplyItem(name: 'Scissors', icon: 'scissors', avail: 2),
  const SchoolSupplyItem(name: 'Correction Tape', icon: 'tape', avail: 0),
  const SchoolSupplyItem(name: 'Index Cards', icon: 'cards', avail: 40),
];

final List<SchoolSupplyItem> ssBorrowingItems = [
  const SchoolSupplyItem(name: 'Calculator', icon: 'calculator', avail: 5),
  const SchoolSupplyItem(name: 'Ruler', icon: 'ruler', avail: 6),
  const SchoolSupplyItem(name: 'Drafting / Drawing Tools', icon: 'compass', avail: 4),
  const SchoolSupplyItem(name: 'Extra Bag', icon: 'bag', avail: 0),
  const SchoolSupplyItem(name: 'Umbrella', icon: 'umbrella', avail: 4),
  const SchoolSupplyItem(name: 'Charger / Cable', icon: 'plug', avail: 3),
  const SchoolSupplyItem(name: 'Stapler', icon: 'stapler', avail: 2),
];

/// Items at or below this available count show the "Low stock" attention state.
const int ssLowStock = 3;
