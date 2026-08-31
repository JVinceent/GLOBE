import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/icons.dart';
import 'icons.dart';

/// Ports `.profile-grid` (~line 1217 of INDEX.HTML) — the two
/// `.profile-mini` shortcut buttons: current points balance -> Rewards tab,
/// and Transactions -> Inbox tab (both just forward to the matching
/// bottom-nav tab in the source, ~line 2095-2096), via acicstance-app's
/// `app/screens/profile/ShortcutGrid.tsx`.
class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key, required this.points, required this.onRewardsPressed, required this.onHistoryPressed});

  final int points;
  final VoidCallback onRewardsPressed;
  final VoidCallback onHistoryPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutTile(
            icon: (color) => StarIcon(color: color, size: 20),
            title: '${_formatPoints(points)} pts',
            subtitle: 'View Rewards',
            onPressed: onRewardsPressed,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: _ShortcutTile(
            icon: (color) => HistoryIcon(color: color, size: 20),
            title: 'Transactions',
            subtitle: 'See history',
            onPressed: onHistoryPressed,
          ),
        ),
      ],
    );
  }

  String _formatPoints(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}

class _ShortcutTile extends StatefulWidget {
  const _ShortcutTile({required this.icon, required this.title, required this.subtitle, required this.onPressed});

  final Widget Function(Color color) icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  State<_ShortcutTile> createState() => _ShortcutTileState();
}

class _ShortcutTileState extends State<_ShortcutTile> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.98),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.icon(theme.colors.blueLight),
              const SizedBox(height: 8),
              Text(
                widget.title,
                style: AppFont.interBold(fontSize: AppFontSize.md, color: theme.colors.textPrimary),
              ),
              Text(
                widget.subtitle,
                style: AppFont.interRegular(fontSize: AppFontSize.sm, color: theme.colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
