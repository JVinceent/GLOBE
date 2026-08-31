/// Ported from acicstance-app's `app/data/fixtures/onboarding.ts`.
library;

class OnboardingSlide {
  const OnboardingSlide({required this.id, required this.headline, required this.desc, required this.grad});

  final String id;
  final String headline;
  final String desc;

  /// Hex pair for the icon tile gradient.
  final (int, int) grad;
}

/// Ported verbatim from the three `.ob-slide` blocks in INDEX.HTML (Phase 3).
final List<OnboardingSlide> onboardingSlides = [
  const OnboardingSlide(
    id: 'queue',
    headline: 'No More Guessing Lines',
    desc: 'Reserve a printing slot or a borrowable item ahead of time, and track your place in line right from class.',
    grad: (0xFF1A8FE8, 0xFF0A6DD8),
  ),
  const OnboardingSlide(
    id: 'services',
    headline: 'One Tap Away',
    desc: 'Printing, supplies, hygiene kits, tutoring, and more — every CICS service, in one place.',
    grad: (0xFF38C4F0, 0xFF1A8FE8),
  ),
  const OnboardingSlide(
    id: 'points',
    headline: 'Points That Pay Off',
    desc: 'Earn aCICSt Points with every service you use, then convert them to Globe Rewards, load, or data.',
    grad: (0xFF00D4F5, 0xFF0A6DD8),
  ),
];

/// Ported from the `#signup-program` <select> options in INDEX.HTML (Phase 2).
const List<String> programOptions = ['BS Computer Science', 'BS Information Technology', 'BS Information Systems'];
