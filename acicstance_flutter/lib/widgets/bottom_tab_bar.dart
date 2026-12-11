import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
 
/// Ports `.bottom-nav` — a frosted "material" tab bar with the
/// brand-gradient FAB floating in the middle, exactly as laid out in the
/// source: Home, Activity, FAB, Rewards, Profile, via acicstance-app's
/// `app/components/BottomTabBar.tsx`. The FAB opens the Globe Student
/// Program deck (replaces the source's `#fabBtn` "not built yet" stub).
class BottomTabItem {
  const BottomTabItem({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
 
const bottomTabItems = [
  BottomTabItem(label: 'Home', icon: Icons.home_outlined),
  BottomTabItem(label: 'Activity', icon: Icons.mail_outline),
  BottomTabItem(label: 'Rewards', icon: Icons.card_giftcard_outlined),
  BottomTabItem(label: 'Profile', icon: Icons.person_outline),
];
 
const _barRadius = Radius.circular(24);
const _fabSize = 60.0;
 
class BottomTabBar extends StatelessWidget {
  const BottomTabBar({super.key, required this.currentIndex, required this.onTap});
 
  final int currentIndex;
  final ValueChanged<int> onTap;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
 
    // The FAB is a Stack sibling of the rounded/clipped bar (not a Row child
    // painted through Transform.translate) — painting it inside the bar's
    // own ClipRRect was cutting its top edge off flush with the bar's
    // rounded-rect boundary. clipBehavior: Clip.none lets its glow and the
    // portion floating above the bar render freely.
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(topLeft: _barRadius, topRight: _barRadius),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.08), offset: const Offset(0, -6), blurRadius: 20),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: _barRadius, topRight: _barRadius),
              child: Container(
                padding: EdgeInsets.only(top: 10, left: 12, right: 12, bottom: bottomInset + 14),
                decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.materialBorder)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _item(context, 0),
                    _item(context, 1),
                    // Reserves the FAB's footprint so the two side pairs sit
                    // exactly where they did when the FAB was a Row child.
                    const SizedBox(width: _fabSize),
                    _item(context, 2),
                    _item(context, 3),
                  ],
                ),
              ),
            ),
          ),
        // marginTop: -30 in the source — floats above the bar's own top
        // edge. Positioned as a Stack sibling (not clipped by the bar's
        // ClipRRect above) with no left/right, so Stack's topCenter
        // alignment centers it horizontally.
        const Positioned(top: -10, child: _Fab()),
      ],
    );
  }
 
  Widget _item(BuildContext context, int index) {
    final colors = AppTheme.of(context).colors;
    final item = bottomTabItems[index];
    final isFocused = index == currentIndex;
    final color = isFocused ? colors.blueLight : colors.textTertiary;
 
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: item.label,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 26, color: color),
              const SizedBox(height: 4),
              Text(item.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
 
class _Fab extends StatelessWidget {
  const _Fab();
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    // In dark mode the bright cyan fill + wide halo glares against the dark
    // surface, so use a deeper fill and a much tighter, fainter shadow.
    final isDark = colors.mode == ThemeMode2.dark;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.globeStudentProgram),
      child: Semantics(
        label: 'Open aCICS services',
        button: true,
        child: Container(
          width: _fabSize,
          height: _fabSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.surface, width: 5),
            gradient: LinearGradient(
              colors: isDark ? [colors.blueMid, Brand.blueDeep] : [colors.blueLight, colors.blueMid],
            ),
            // Symmetric, zero-offset shadows (rather than the shared,
            // downward-offset `brandGlow`) so the halo bleeds evenly
            // outward on every side, matching the reference.
            boxShadow: isDark
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10)]
                : [
                    BoxShadow(color: colors.blueMid.withValues(alpha: 0.38), blurRadius: 18, spreadRadius: 1),
                    BoxShadow(color: colors.blueLight.withValues(alpha: 0.22), blurRadius: 38, spreadRadius: 6),
                  ],
          ),
          alignment: Alignment.center,
          child: Image.asset('assets/brand/logo-mark-white.png', width: 26, height: 26, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
