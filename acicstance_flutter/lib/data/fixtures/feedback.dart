import '../../models/models.dart';

/// Ported from `concernOffices` + the `#fb-type` <select> options in
/// INDEX.HTML, via acicstance-app's `app/data/fixtures/feedback.ts`.
final List<ConcernTypeOption> concernTypeOptions = [
  const ConcernTypeOption(
    value: ConcernType.service,
    label: 'A pantry service issue (printing, supplies, hygiene kits, tutoring, contests, WiFi)',
    officeLabel: 'the aCICStance Corner Coordinators',
  ),
  const ConcernTypeOption(
    value: ConcernType.drrm,
    label: 'Disaster preparedness / emergency concern',
    officeLabel: 'the CICS DRRM Committee',
  ),
  const ConcernTypeOption(
    value: ConcernType.facility,
    label: 'Facility, safety, or accessibility concern',
    officeLabel: 'the Office of Student Affairs',
  ),
  const ConcernTypeOption(
    value: ConcernType.other,
    label: 'Something else',
    officeLabel: 'the CICS Student Council',
  ),
];
