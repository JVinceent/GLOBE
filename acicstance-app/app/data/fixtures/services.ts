import type { Service } from '../types';

/**
 * Ported verbatim from the `services` array in INDEX.HTML (source order matters —
 * `openServiceByIndex()` there routes by array position, so this order must not change
 * without updating the route mapping). Index 4 (tutoring) has no destination screen in
 * the source; `route` is intentionally omitted for it.
 */
export const services: Service[] = [
  {
    id: 'printing',
    name: 'Free Printing',
    desc: 'Print your requirements at no extra cost — thesis pages, handouts, and more.',
    route: 'printing',
    iconGrad: ['#38C4F0', '#0A6DD8'],
    gradLight: ['#FCE7F3', '#EDE9FE'],
    gradDark: ['#1E1730', '#241A38'],
    // hasPhoto: true — the source's Free Printing card is photo-backed, but that
    // photo is an inline base64 data URI with no extractable source file (see
    // Service['image'] doc comment in ../types.ts). Left as a gradient card until
    // a real asset is supplied; ServiceCard renders either shape correctly.
  },
  {
    id: 'schoolSupplies',
    name: 'School Supplies',
    desc: 'Borrow or request everyday supplies when you’re caught without them.',
    route: 'schoolSupplies',
    iconGrad: ['#3B82F6', '#6366F1'],
    gradLight: ['#DBEAFE', '#E0E7FF'],
    gradDark: ['#131C34', '#171B3E'],
  },
  {
    id: 'hygiene',
    name: 'Hygiene Kits',
    desc: 'Basic hygiene essentials, available when you need them most.',
    route: 'hygiene',
    iconGrad: ['#14B8A6', '#22D3EE'],
    gradLight: ['#CCFBF1', '#DFF7F2'],
    gradDark: ['#0E2420', '#122A26'],
  },
  {
    id: 'reviewerHub',
    name: 'Reviewer Hub',
    desc: 'Shared reviewers and study materials passed down from past batches.',
    route: 'reviewerHub',
    iconGrad: ['#A78BFA', '#7C3AED'],
    gradLight: ['#EDE9FE', '#F3E8FF'],
    gradDark: ['#201531', '#251937'],
  },
  {
    id: 'tutoring',
    name: 'Student-to-Student Tutoring (CICSTEM Upgrade)',
    desc: 'Get paired with a fellow student for extra help in tough subjects.',
    // No `route` — prototype stub: shows "this screen isn't built yet." (Migration.md
    // rule: preserve explicit stubs, don't invent the destination).
    iconGrad: ['#10B981', '#3B82F6'],
    gradLight: ['#DCFCE7', '#DBEAFE'],
    gradDark: ['#102A22', '#142640'],
  },
  {
    id: 'academicContest',
    name: 'Academic Contest Support',
    desc: 'Limited financial support for students representing CICS in academic competitions.',
    route: 'academicContest',
    iconGrad: ['#FBBF24', '#FB7185'],
    gradLight: ['#FFEDD5', '#FCE7D6'],
    gradDark: ['#2A1B10', '#2E1D16'],
  },
  {
    id: 'drrm',
    name: 'DRRM-related Assistance',
    desc: 'Support and resources tied to disaster preparedness and response.',
    route: 'drrm',
    iconGrad: ['#0EA5E9', '#22D3EE'],
    gradLight: ['#E0F2FE', '#CFFAFE'],
    gradDark: ['#0D2230', '#0F2A36'],
  },
];
