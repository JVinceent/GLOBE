import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.ss-mode-card` (~line 785 of INDEX.HTML) — the Granting/Borrowing
/// mode selector, via acicstance-app's `app/screens/schoolSupplies/
/// ModeCard.tsx`. The selected state's gradient wash
/// (`rgba(10,109,216,.16)` -> `rgba(56,196,240,.1)`) is a literal,
/// theme-independent color pair in the source (not a CSS var), so it's
/// reproduced literally here too rather than mapped to a theme token.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.icon,
    required this.name,
    required this.desc,
    required this.selected,
    required this.onPressed,
  });

  final Widget icon;
  final String name;
  final String desc;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: selected ? colors.blueLight : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            if (selected)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0x290A6DD8), Color(0x1A38C4F0)],
                    ),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 32, height: 32, child: Center(child: icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppFont.poppinsBold(
                          fontSize: AppFontSize.md,
                          color: selected ? colors.blueLight : colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        desc,
                        style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary)
                            .copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
