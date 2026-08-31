import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Generic surface container — the shared base every flat card in the
/// source sits on, via acicstance-app's `app/components/Card.tsx`.
enum AppCardRadius { md, lg }

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.radius = AppCardRadius.md,
    this.elevated = true,
    this.margin,
    this.padding,
  });

  final Widget child;

  /// md matches the generic `.rw-card`/`.inv-cat-row` radius; lg matches the
  /// rounder "premium card" face used by Notifications/Rewards (ns-card,
  /// rw-balance).
  final AppCardRadius radius;
  final bool elevated;
  final EdgeInsets? margin;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: margin,
      padding: padding ?? EdgeInsets.all(AppSpacing.xl),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(radius == AppCardRadius.lg ? AppRadii.lg : AppRadii.md),
        boxShadow: elevated ? theme.shadows.card : null,
      ),
      child: child,
    );
  }
}
