/// Barrel export — mirrors acicstance-app's `app/data/index.ts` pattern.
/// Domain data contracts for the migration. These describe the SHAPE of
/// prototype data only — nothing here implies a real backend. Every value
/// currently comes from local fixtures under `lib/data/fixture_data`, mirroring
/// the arrays/objects hardcoded in INDEX.HTML (`services`,
/// `inventoryCategories`, `events`, `redeemOptions`, etc). Do not put mock
/// data directly in screens — import fixtures, which satisfy these types.
library;

export 'user.dart';
export 'status.dart';
export 'service.dart';
export 'inventory.dart';
export 'request.dart';
export 'my_requests.dart';
export 'queue.dart';
export 'rewards.dart';
export 'event.dart';
export 'faq.dart';
export 'feedback.dart';
export 'printing.dart';
export 'school_supplies.dart';
export 'resource_request.dart';
export 'academic_contest.dart';
export 'drrm.dart';
export 'notification.dart';
export 'app_config.dart';
export 'print_request.dart';
export 'item_request.dart';
export 'officer_console.dart';
