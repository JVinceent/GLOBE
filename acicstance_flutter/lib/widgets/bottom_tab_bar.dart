import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';

/// Ports `.bottom-nav` — a frosted "material" tab bar with the
/// brand-gradient FAB floating in the middle, exactly as laid out in the
/// source: Home, Inbox, FAB, Rewards, Profile, via acicstance-app's
/// `app/components/BottomTabBar.tsx`. The FAB is wired to the same "this
/// screen isn't built yet." stub as the source's `#fabBtn` — do not invent a
/// destination for it.
class BottomTabItem {
  const BottomTabItem({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

const bottomTabItems = [
  BottomTabItem(label: 'Home', icon: Icons.home_outlined),
  BottomTabItem(label: 'Inbox', icon: Icons.mail_outline),
  BottomTabItem(label: 'Rewards', icon: Icons.card_giftcard_outlined),
  BottomTabItem(label: 'Profile', icon: Icons.person_outline),
];

class BottomTabBar extends StatelessWidget {
  const BottomTabBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(top: 10, left: 12, right: 12, bottom: bottomInset + 14),
          decoration: BoxDecoration(
            color: colors.materialBg,
            border: Border(top: BorderSide(color: colors.materialBorder)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _item(context, 0),
              _item(context, 1),
              _Fab(),
              _item(context, 2),
              _item(context, 3),
            ],
          ),
        ),
      ),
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
              Icon(item.icon, size: 21, color: color),
              const SizedBox(height: 3),
              Text(item.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    // marginTop: -30 in the source — the FAB floats above the bar's own
    // top edge rather than sitting inline with the other tab items.
    return Transform.translate(
      offset: const Offset(0, -30),
      child: GestureDetector(
        onTap: () => context.read<ToastStore>().show('aCICS quick actions — this screen isn’t built yet.'),
        child: Semantics(
          label: 'Open aCICS services',
          button: true,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.surface, width: 5),
              gradient: LinearGradient(colors: [colors.blueLight, colors.blueMid]),
              boxShadow: theme.shadows.brandGlow,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.add_circle_outline, size: 24, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
