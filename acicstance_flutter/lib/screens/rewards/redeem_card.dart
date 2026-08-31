import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../state/toast_store.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `#redeemCard` (~line 1178 of INDEX.HTML) — the "Redeem Points"
/// preview card: a 2-up grid of [options] tiles plus a "View More →" CTA,
/// via acicstance-app's `app/screens/rewards/RedeemCard.tsx`. Tapping any
/// tile, or the CTA, is an explicit prototype stub in the source (~line
/// 3088, 3091) — do NOT wire these to a real redemption/transaction flow
/// (Migration.md Phase 6's critical distinction).
class RedeemCard extends StatelessWidget {
  const RedeemCard({super.key, required this.options});

  final List<Reward> options;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Redeem Points',
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.md + 2, color: theme.colors.textPrimary),
              ),
              Text(
                '10 pts = ₱1',
                style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: theme.colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // `redeemOptions` renders as a fixed 2-column grid (`.redeem-grid`,
          // CSS Grid with `grid-template-columns:1fr 1fr`) — chunked into
          // row-pairs here since Flutter Column/Row has no CSS Grid; a
          // leftover odd tile gets a same-width invisible spacer so it
          // doesn't stretch to fill the row.
          for (final (i, pair) in _chunkPairs(options).indexed) ...[
            if (i > 0) SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _RewardTile(reward: pair.$1)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: pair.$2 != null ? _RewardTile(reward: pair.$2!) : const SizedBox.shrink()),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.lg),
          _PressScale(
            onTap: () => context.read<ToastStore>().show('Redeem Points — this screen isn’t built yet.'),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colors.blueMid,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                boxShadow: theme.shadows.brandGlow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GiftIcon(size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'View More →',
                    style: AppFont.interBold(fontSize: AppFontSize.lg, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// See the RN source comment above — chunks [items] into row-pairs.
  List<(Reward, Reward?)> _chunkPairs(List<Reward> items) {
    final pairs = <(Reward, Reward?)>[];
    for (var i = 0; i < items.length; i += 2) {
      pairs.add((items[i], i + 1 < items.length ? items[i + 1] : null));
    }
    return pairs;
  }
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({required this.reward});

  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return _PressScale(
      onTap: () => context.read<ToastStore>().show('Redeem ${reward.name} — this screen isn’t built yet.'),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              reward.name,
              style: AppFont.interBold(fontSize: AppFontSize.base, color: theme.colors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              '${reward.costPts} pts',
              style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: theme.colors.blueLight),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared `onPressIn`/`onPressOut` scale-to-0.97 tap feedback, matching the
/// RN source's `withTiming` press animation on both the tiles and the CTA.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}
