import type { FaqEntry } from '../types';

/** Ported verbatim from `faqs` in INDEX.HTML. */
export const faqs: FaqEntry[] = [
  { id: 'what-is', q: 'What is aCICStance Corner?', a: 'A CICS pantry-style program that provides free printing, WiFi access, hygiene kits, school supplies, and Globe SIM cards to students who need them.' },
  { id: 'earn-points', q: 'How do I earn aCICST Points?', a: 'You earn points automatically for things like completing a printing request, claiming WiFi access, or referring a classmate. See the full list under Rewards → How to Earn.' },
  { id: 'redeem-points', q: 'How do I redeem my points?', a: '10 pts = ₱1. Go to the Rewards tab and open Redeem Points to see what’s available.' },
  { id: 'request-status', q: 'How do I check my request status?', a: 'Open the Inbox tab to see Now Serving and your ticket’s queue position, plus your full transaction history.' },
  { id: 'inventory', q: 'Where can I see current inventory?', a: 'Home → Quick Access → Inventory shows what’s available to borrow or claim right now.' },
  { id: 'contact', q: 'Who do I contact with a concern?', a: 'Profile → Feedback & Referral routes your message straight to the right CICS office.' },
];
