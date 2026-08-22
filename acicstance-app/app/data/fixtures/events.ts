import type { EventItem } from '../types';

/**
 * Ported from the `events` array in INDEX.HTML ("Check This Out" + All Events).
 * Source images were inline base64 data URIs; the same photos exist as standalone
 * files in the repo root and are copied into app/assets/events for a normal RN
 * `require()` asset instead of a multi-hundred-KB inline string.
 *
 * The third event's `desc` (a long marketing paragraph, ~line 3500) is now
 * verified verbatim in full — Phase 15 (Events) re-extracted the complete
 * text via a targeted search, resolving the earlier phase's documented gap.
 */
export const events: EventItem[] = [
  {
    id: 'class-suspension',
    badge: 'Announcement',
    name: 'Class Suspension',
    desc: 'With continued heavy rainfall expected due to the storm, face-to-face classes are suspended in all levels tomorrow, August 20, 2026 (Thursday). Classes will shift to online learning.',
    date: 'August 20, 2026',
    time: 'Time TBA',
    location: 'Location TBA',
    image: require('../../assets/events/class-suspension.jpg'),
  },
  {
    id: 'lima-campus',
    badge: 'BatStateU',
    name: 'Opening of LIMA Campus',
    desc: 'Day One is officially done, Red Spartans.\n\nThe campus came alive as players filled the halls, reconnected with familiar faces, met new ones, and settled into a new academic year. From the first login to the last moments of the day, every part of the experience became part of the story.\n\nThe campaign has begun. What’s your next move?',
    date: 'August 17, 2026',
    time: 'Time TBA',
    location: 'Location TBA',
    image: require('../../assets/events/lima-campus.jpg'),
  },
  {
    id: 'globe-launchpad',
    badge: 'Globe Launch Pad',
    name: 'Globe Empowers Student Innovators Through Launchpad 2026',
    desc: 'Globe is strengthening its commitment to the youth and their innovation opportunities through Globe Launchpad 2026, a platform under the Globe Student Program that helps youth-led organizations turn bold ideas into real-world solutions. Bringing together 120 student leaders from 50 organizations nationwide, the program provides mentorship from Globe experts, live pitching opportunities, funding, and access to Globe 5G and AI-enabled tools to help participants create meaningful impact in their campuses and communities.',
    date: 'August 4, 2026',
    time: 'Time TBA',
    location: 'Location TBA',
    image: require('../../assets/events/globe-launchpad.jpg'),
  },
];
