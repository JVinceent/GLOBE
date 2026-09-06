import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
 
/// Ports `.ss-mode-card` (~line 785 of INDEX.HTML) — the Granting/Borrowing
/// mode selector, via acicstance-app's `app/screens/schoolSupplies/
/// ModeCard.tsx`. The selected state's gradient wash
/// (`rgba(10,109,216,.16)` -> `rgba(56,196,240,.1)`) is a literal,
/// theme-independent color pair in the source (not a CSS var), so it's
/// reproduced literally here too rather than mapped to a theme token.
///
/// No longer takes a leading icon (dropped per request, for a cleaner
/// look). The selected-state gradient now lives directly on the outer
/// `Container`'s own `decoration` rather than a `Positioned.fill` nested
/// inside the padded content — that inner placement was the reason only
/// the middle of the card lit up blue while a ring of plain gray stayed
/// visible around the edge, matching the card's own `padding`.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.name,
    required this.desc,
    required this.selected,
    required this.onPressed,
  });
 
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
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? null : colors.surface2,
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x290A6DD8), Color(0x1A38C4F0)],
                )
              : null,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: selected ? colors.blueLight : Colors.transparent, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 2),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.blueLight : Colors.transparent,
                border: Border.all(color: selected ? colors.blueLight : colors.border, width: 1.6),
              ),
              alignment: Alignment.center,
              child: selected ? Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white)) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: selected ? colors.blueLight : colors.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}