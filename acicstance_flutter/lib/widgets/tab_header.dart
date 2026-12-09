import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/home/icons.dart';
import '../screens/home/reveal.dart';
import '../state/notifications_store.dart';
import '../theme/app_theme.dart';

class TabHeader extends StatelessWidget {
  const TabHeader({super.key, this.onTapNotifications, this.onTapSearch});

  final VoidCallback? onTapNotifications;

  /// Shows a search button left of the bell. Only Home passes it.
  final VoidCallback? onTapSearch;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Reveal(
      fromY: -8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 6, AppSpacing.xxl, 22),
        child: Row(
          children: [
            Image.asset('assets/brand/logo-mark.png', width: 26, height: 26, fit: BoxFit.contain),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'aCICStance Corner',
                style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
              ),
            ),
            if (onTapSearch != null) ...[
              Semantics(
                button: true,
                label: 'Search',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTapSearch,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.search_rounded, color: colors.blueLight, size: 22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            NotificationBell(onPressed: onTapNotifications),
          ],
        ),
      ),
    );
  }
}

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final unreadCount = context.select((NotificationsStore store) => store.unreadCount);

    return Tooltip(
      message: 'Notifications',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                NotificationBellIcon(color: colors.blueLight),
                if (unreadCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: NotificationBadge(count: unreadCount),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
