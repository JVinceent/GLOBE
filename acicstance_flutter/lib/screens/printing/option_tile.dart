import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

/// Ports `.redeem-tile` + `.redeem-tile.selected` (~line 767 of INDEX.HTML)
/// — the selectable option tile used throughout the print settings editor
/// (paper type, color, quality, arrangement, pages), via acicstance-app's
/// `app/screens/printing/OptionTile.tsx`. Rewards' reward tile (Phase 6)
/// uses the same base shape but is never selectable, so this stays a
/// fresh, selection-aware sibling rather than a shared primitive neither
/// screen fully needs.
class OptionTile extends StatefulWidget {
  const OptionTile({super.key, required this.option, required this.selected, required this.onPressed});

  final PrintTileOption option;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<OptionTile> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final selected = widget.selected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: selected ? colors.blueLight.withValues(alpha: 0.10) : colors.surface2,
            border: Border.all(color: selected ? colors.blueLight : Colors.transparent),
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Text(
            widget.option.name,
            style: AppFont.interBold(fontSize: AppFontSize.base, color: selected ? colors.blueLight : colors.textPrimary),
          ),
        ),
      ),
    );
  }
}
