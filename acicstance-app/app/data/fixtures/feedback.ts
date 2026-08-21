import type { ConcernTypeOption } from '../types';

/** Ported from `concernOffices` + the `#fb-type` <select> options in INDEX.HTML. */
export const concernTypeOptions: ConcernTypeOption[] = [
  {
    value: 'service',
    label: 'A pantry service issue (printing, supplies, hygiene kits, tutoring, contests, WiFi)',
    officeLabel: 'the aCICStance Corner Coordinators',
  },
  {
    value: 'drrm',
    label: 'Disaster preparedness / emergency concern',
    officeLabel: 'the CICS DRRM Committee',
  },
  {
    value: 'facility',
    label: 'Facility, safety, or accessibility concern',
    officeLabel: 'the Office of Student Affairs',
  },
  {
    value: 'other',
    label: 'Something else',
    officeLabel: 'the CICS Student Council',
  },
];
