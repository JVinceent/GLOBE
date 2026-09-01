import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `#drrmResourceGrid`/`.drrm-resource-chip` (~line 1543, 2936-2938
/// of INDEX.HTML) — a fixed 2-column CSS Grid in the source; chunked into
/// row-pairs the same way `printing/tile_grid.dart` (Phase 11) and School
/// Supplies'/Reviewer Hub's 2-up grids handle it, since Flutter has no CSS
/// Grid, via acicstance-app's `app/screens/drrm/ResourceChipGrid.tsx`.
/// Deliberately not interactive — the source never attaches a tap handler
/// to these chips; no quantities, no cart.
class ResourceChipGrid extends StatelessWidget {
  const ResourceChipGrid({super.key, required this.items});

  final List<DrrmResourceItem> items;

  @override
  Widget build(BuildContext context) {
    final pairs = <(DrrmResourceItem, DrrmResourceItem?)>[];
    for (var i = 0; i < items.length; i += 2) {
      pairs.add((items[i], i + 1 < items.length ? items[i + 1] : null));
    }

    return Column(
      children: [
        for (final (i, pair) in pairs.indexed) ...[
          if (i > 0) SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(child: _ResourceChip(item: pair.$1)),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: pair.$2 != null ? _ResourceChip(item: pair.$2!) : const SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }
}

class _ResourceChip extends StatelessWidget {
  const _ResourceChip({required this.item});

  final DrrmResourceItem item;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 11),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        boxShadow: theme.shadows.card,
      ),
      child: Row(
        children: [
          drrmIcon(item.icon, colors.blueLight, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.name,
              style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textPrimary).copyWith(height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}
