import '../../models/models.dart';

/// Ported verbatim from `acsItems` (INDEX.HTML ~line 2856-2863), via
/// acicstance-app's `app/data/fixtures/academicContest.ts`. Deliberately
/// simple: a static list of what's available plus one action — no
/// quantities, no cart, no tracking (the source's own comment: "explicitly
/// out of scope for this first pass").
final List<SupportItem> acsItems = [
  const SupportItem(name: 'Contest Registration Fee', desc: 'Partial or full coverage of official contest registration costs.', icon: 'ticket'),
  const SupportItem(name: 'Transportation Allowance', desc: 'Assistance for fare or travel costs to and from the competition venue.', icon: 'bus'),
  const SupportItem(name: 'Printing & Contest Materials', desc: 'Covers printing of requirements, scripts, or presentation materials.', icon: 'printer'),
  const SupportItem(name: 'Meal Allowance', desc: 'Meal support for the duration of the competition.', icon: 'mug'),
  const SupportItem(name: 'Competition Merchandise / Uniform', desc: 'Support for required team shirts, uniforms, or contest merchandise.', icon: 'shirt'),
  const SupportItem(name: 'Competitor Promotion & Recognition', desc: 'Announcements, features, and recognition for CICS competitors.', icon: 'megaphone'),
];
