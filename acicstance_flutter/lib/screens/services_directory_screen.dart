import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/services.dart' as services_fixture;
import '../router/open_service.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/profile_row.dart';
import '../widgets/screen.dart';
import 'home/icons.dart';

/// Phase 8 — Services Directory.
///
/// Ports INDEX.HTML's `#servicesDirectoryView` (~line 1549): a full,
/// scrollable list of every service — deliberately a plain list, not
/// another carousel (the source's own comment: "not a carousel or dropdown:
/// a full, scrollable list of every service in one place"). Reached from
/// Home's "View More Services" link (Phase 4), via acicstance-app's
/// `app/screens/ServicesDirectory.tsx`.
///
/// Each row renders the same `services` fixture Home's carousel already
/// uses (same icon, name, description) and resolves through the exact same
/// [openService] helper (already extracted in Phase 4/6's `router/
/// open_service.dart`) — Migration.md Phase 8's critical requirement that a
/// service opened from either entry point reaches the same destination.
///
/// Reuses [ProfileRow] (Phase 7) via its `iconGradient` parameter, built
/// specifically for this phase's per-service gradient icon tiles, rather
/// than inventing a new row shape.
class ServicesDirectoryScreen extends StatelessWidget {
  const ServicesDirectoryScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final toastStore = context.read<ToastStore>();

    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text(
                  'All Services',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          AppCard(
            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, service) in services_fixture.services.indexed)
                  ProfileRow(
                    icon: serviceIcon(service.id),
                    iconGradient: (Color(service.iconGrad.$1), Color(service.iconGrad.$2)),
                    title: service.name,
                    subtitle: service.desc,
                    onPressed: () => openService(context, service, toastStore),
                    isLast: i == services_fixture.services.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
