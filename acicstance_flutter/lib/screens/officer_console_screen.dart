import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/profile_row.dart';
import 'officer_console/console_page.dart';

/// The officer console hub (B5): every desk tool in one place, so officers
/// run a day without Supabase Studio. Members & roles shows for admins only
/// (the server checks again — `set_user_role`).
class OfficerConsoleScreen extends StatelessWidget {
  const OfficerConsoleScreen({super.key, required this.onBack, required this.onOpen});

  final VoidCallback onBack;

  /// Opens a console route (AppRoutes.officer…).
  final ValueChanged<String> onOpen;

  static const printQueue = 'print-queue';
  static const itemRequests = 'item-requests';
  static const stock = 'stock';
  static const slots = 'slots';
  static const events = 'events';
  static const faqs = 'faqs';
  static const members = 'members';

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final isAdmin = context.watch<AuthStore>().currentUser?.isAdmin ?? false;
    final rows = [
      (Icons.print_outlined, 'Print queue', 'Open files and move jobs along', printQueue),
      (Icons.inventory_2_outlined, 'Item requests', 'Hand out supplies, take back loans, reservations', itemRequests),
      (Icons.tune, 'Stock', 'Update counts after restocking or a count', stock),
      (Icons.event_available_outlined, 'Slots', 'Open printing, binding and tutoring slots', slots),
      (Icons.campaign_outlined, 'Events', 'Add, edit or hide events on Home', events),
      (Icons.help_outline, 'FAQs', 'Keep the answers students see up to date', faqs),
      if (isAdmin) (Icons.manage_accounts_outlined, 'Members & roles', 'Make someone an officer (admins)', members),
    ];
    return ConsolePage(
      title: 'Officer console',
      onBack: onBack,
      child: AppCard(
        margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, (icon, title, subtitle, id)) in rows.indexed)
              ProfileRow(
                icon: Icon(icon, size: 20, color: colors.blueLight),
                title: title,
                subtitle: subtitle,
                onPressed: () => onOpen(id),
                isLast: i == rows.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}
