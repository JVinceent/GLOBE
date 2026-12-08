/// Fixed app copy and display rules that ship with the app — NOT backend
/// data. Kept apart from `data/fixture_data/` (which the repository layer
/// replaces) so it's obvious what stays local after the backend lands.
library;

export 'academic_contest.dart';
export 'drrm.dart';
export 'onboarding.dart';
export 'stock.dart';
export 'service_styles.dart';
export 'tutoring.dart';
