import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Stand-in body for every screen not yet migrated. Exists ONLY so Phase 0's
/// navigation graph is fully traversable for smoke testing — it renders no
/// feature UI and must be replaced (not extended) by the phase that owns the
/// route, per acicstance-app's `app/navigation/types.ts` route -> phase
/// mapping (Migration.md). Ported from acicstance-app's
/// `app/screens/PlaceholderScreen.tsx`.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, required this.phase, this.showBack = true});

  final String title;
  final String phase;

  /// False for the four tab roots, which have no back button in the source either.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            if (showBack && canPop)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Back from $title',
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$phase — not yet migrated',
                        textAlign: TextAlign.center,
                        style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
