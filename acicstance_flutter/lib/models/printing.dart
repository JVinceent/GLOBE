/// Free Printing (Phase 11). Ported from `paperTypes`/`qualities`/
/// `arrangements`/`colorTypes`/`pagesOptions` in INDEX.HTML (~line
/// 2174-2196) via acicstance-app's `app/data/types.ts` — every tile grid in
/// the print settings editor renders one of these lists via the same generic
/// template, keyed only by `name` for display. Front-end only: file
/// selection, price/points math, and submission are all local — there is no
/// backend printing service (Migration.md Phase 11).
library;

class PrintTileOption {
  const PrintTileOption({required this.name});

  final String name;
}

/// `rate` is the base ₱/page price for this paper size.
class PrintPaperType extends PrintTileOption {
  const PrintPaperType({required super.name, required this.size, required this.rate});

  final String size;
  final double rate;
}

/// `add` is a ₱/page price delta applied on top of the paper's base rate
/// (can be negative, e.g. Draft quality, Black & White).
class PrintPriceModifier extends PrintTileOption {
  const PrintPriceModifier({required super.name, required this.add});

  final double add;
}
