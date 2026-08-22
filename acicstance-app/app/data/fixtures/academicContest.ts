import type { SupportItem } from '../types';

/**
 * Ported verbatim from `acsItems` (INDEX.HTML ~line 2856-2863). Deliberately
 * simple: a static list of what's available plus one action — no
 * quantities, no cart, no tracking (the source's own comment: "explicitly
 * out of scope for this first pass").
 */
export const acsItems: SupportItem[] = [
  { name: 'Contest Registration Fee', desc: 'Partial or full coverage of official contest registration costs.', icon: 'ticket' },
  { name: 'Transportation Allowance', desc: 'Assistance for fare or travel costs to and from the competition venue.', icon: 'bus' },
  { name: 'Printing & Contest Materials', desc: 'Covers printing of requirements, scripts, or presentation materials.', icon: 'printer' },
  { name: 'Meal Allowance', desc: 'Meal support for the duration of the competition.', icon: 'mug' },
  { name: 'Competition Merchandise / Uniform', desc: 'Support for required team shirts, uniforms, or contest merchandise.', icon: 'shirt' },
  { name: 'Competitor Promotion & Recognition', desc: 'Announcements, features, and recognition for CICS competitors.', icon: 'megaphone' },
];
