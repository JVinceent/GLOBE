export interface OnboardingSlide {
  id: string;
  headline: string;
  desc: string;
  /** hex pair for the icon tile gradient */
  grad: [string, string];
}

/** Ported verbatim from the three `.ob-slide` blocks in INDEX.HTML (Phase 3). */
export const onboardingSlides: OnboardingSlide[] = [
  {
    id: 'queue',
    headline: 'No More Guessing Lines',
    desc: 'Reserve a printing slot or a borrowable item ahead of time, and track your place in line right from class.',
    grad: ['#1a8fe8', '#0a6dd8'],
  },
  {
    id: 'services',
    headline: 'One Tap Away',
    desc: 'Printing, supplies, hygiene kits, tutoring, and more — every CICS service, in one place.',
    grad: ['#38c4f0', '#1a8fe8'],
  },
  {
    id: 'points',
    headline: 'Points That Pay Off',
    desc: 'Earn aCICSt Points with every service you use, then convert them to Globe Rewards, load, or data.',
    grad: ['#00d4f5', '#0a6dd8'],
  },
];

/** Ported from the `#signup-program` <select> options in INDEX.HTML (Phase 2). */
export const programOptions = [
  'BS Computer Science',
  'BS Information Technology',
  'BS Information Systems',
] as const;
