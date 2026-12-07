/// Ported from acicstance-app's `app/data/fixtures/onboarding.ts`.
library;

class OnboardingSlide {
  const OnboardingSlide({
    required this.id,
    required this.headline,
    required this.highlight,
    required this.desc,
    required this.backgroundAsset,
  });

  final String id;
  final String headline;
  final String highlight;
  final String desc;

  final String backgroundAsset;
}

const List<OnboardingSlide> onboardingSlides = [
  OnboardingSlide(
    id: 'services',
    headline: 'Everything You Need,',
    highlight: 'One Tap Away',
    desc: 'Printing, school supplies, hygiene kits, tutoring, and more — '
        'all in one place for CICS students.',
    backgroundAsset: 'assets/onboarding/student-services.jpg',
  ),
  OnboardingSlide(
    id: 'queue',
    headline: 'Skip the',
    highlight: 'Guesswork',
    desc: 'Reserve a printing slot or a borrowable item ahead of time, '
        "then track your place in line — even while you're in class.",
    backgroundAsset: 'assets/onboarding/queue-tracking.jpg',
  ),
  OnboardingSlide(
    id: 'points',
    headline: 'Points That',
    highlight: 'Pay Off',
    desc: 'Earn aCICSt Points every time you use a service, '
        'then redeem them for Globe Rewards, load, or data.',
    backgroundAsset: 'assets/onboarding/rewards.jpg',
  ),
];

/// Ported from the `#signup-program` <select> options in INDEX.HTML (Phase 2).
const List<String> programOptions = ['BS Computer Science', 'BS Information Technology', 'BS Information Systems'];
