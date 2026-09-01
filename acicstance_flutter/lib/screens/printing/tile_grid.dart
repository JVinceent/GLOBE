import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import 'option_tile.dart';

/// Ports `.redeem-grid`/`.print-tile-grid` (~line 585, 755 of INDEX.HTML) —
/// a fixed 2-column CSS Grid in the source; chunked into row-pairs here the
/// same way Rewards' redeem grid (Phase 6) handles its own 2-up grid, since
/// Flutter has no CSS Grid, via acicstance-app's
/// `app/screens/printing/TileGrid.tsx`.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.options, required this.selectedIndex, required this.onSelect});

  final List<PrintTileOption> options;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final pairs = <(PrintTileOption, PrintTileOption?)>[];
    for (var i = 0; i < options.length; i += 2) {
      pairs.add((options[i], i + 1 < options.length ? options[i + 1] : null));
    }

    return Column(
      children: [
        for (final (i, pair) in pairs.indexed) ...[
          if (i > 0) SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OptionTile(
                  option: pair.$1,
                  selected: selectedIndex == i * 2,
                  onPressed: () => onSelect(i * 2),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: pair.$2 != null
                    ? OptionTile(
                        option: pair.$2!,
                        selected: selectedIndex == i * 2 + 1,
                        onPressed: () => onSelect(i * 2 + 1),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
