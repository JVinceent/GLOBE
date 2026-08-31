/// FAQs (Phase 15). Ported from acicstance-app's `app/data/types.ts`.
library;

class FaqEntry {
  const FaqEntry({required this.id, required this.q, required this.a});

  final String id;
  final String q;
  final String a;
}
