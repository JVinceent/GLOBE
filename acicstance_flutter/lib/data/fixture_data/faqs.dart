import '../../models/models.dart';

/// Ported verbatim from the `faqs` array in INDEX.HTML (~line 3469-3476), via
/// acicstance-app's `app/data/fixtures/faqs.ts`. The source has no per-item
/// id (each row is built and wired up inline via `faqs.forEach`) — `id` here
/// is a synthesized stable slug for widget keys and navigation, same
/// technique already used for [EventItem.id].
final List<FaqEntry> faqs = [
  const FaqEntry(
    id: 'what-is-acicstance-corner',
    q: 'What is aCICStance Corner?',
    a: 'A CICS pantry-style program that provides free printing, WiFi access, hygiene kits, school supplies, and Globe SIM cards to students who need them.',
  ),
  const FaqEntry(
    id: 'how-do-i-earn-points',
    q: 'How do I earn aCICST Points?',
    a: 'You earn points automatically for things like completing a printing request, claiming WiFi access, or referring a classmate. See the full list under Rewards → How to Earn.',
  ),
  const FaqEntry(
    id: 'how-do-i-redeem-points',
    q: 'How do I redeem my points?',
    a: '10 pts = ₱1. Go to the Rewards tab and open Redeem Points to see what’s available.',
  ),
  const FaqEntry(
    id: 'how-do-i-check-request-status',
    q: 'How do I check my request status?',
    a: 'Open the Inbox tab to see Now Serving and your ticket’s queue position, plus your full transaction history.',
  ),
  const FaqEntry(
    id: 'where-can-i-see-inventory',
    q: 'Where can I see current inventory?',
    a: 'Home → Quick Access → Inventory shows what’s available to borrow or claim right now.',
  ),
  const FaqEntry(
    id: 'who-do-i-contact-with-a-concern',
    q: 'Who do I contact with a concern?',
    a: 'Profile → Feedback & Referral routes your message straight to the right CICS office.',
  ),
];
