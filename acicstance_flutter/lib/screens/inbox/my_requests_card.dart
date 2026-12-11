import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports the reference "Activity" screen's "My Requests" card — a
/// four-item quick-action grid (Request Status / In Progress / To Receive
/// / To Rate) with count badges, each tappable through to its own list
/// screen. Counts are supplied by the caller (driven by real fixture data,
/// not hardcoded) so the badges always reflect the actual item count per
/// category, including zero (no badge shown).
class MyRequestsCard extends StatelessWidget {
  const MyRequestsCard({
    super.key,
    required this.requestStatusCount,
    required this.inProgressCount,
    required this.toReceiveCount,
    required this.toRateCount,
    required this.onRequestStatusPressed,
    required this.onInProgressPressed,
    required this.onToReceivePressed,
    required this.onToRatePressed,
  });

  final int requestStatusCount;
  final int inProgressCount;
  final int toReceiveCount;
  final int toRateCount;
  final VoidCallback onRequestStatusPressed;
  final VoidCallback onInProgressPressed;
  final VoidCallback onToReceivePressed;
  final VoidCallback onToRatePressed;

  static const _iconCircleSize = 48.0;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    final items = [
      (icon: Icons.description_outlined, label: 'Request Status', count: requestStatusCount, onTap: onRequestStatusPressed),
      (icon: Icons.access_time, label: 'In Progress', count: inProgressCount, onTap: onInProgressPressed),
      (icon: Icons.inventory_2_outlined, label: 'To Receive', count: toReceiveCount, onTap: onToReceivePressed),
      (icon: Icons.star_border, label: 'To Rate', count: toRateCount, onTap: onToRatePressed),
    ];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'My Requests',
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl - 3, color: colors.textPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: item.onTap,
                    child: Column(
                      children: [
                        SizedBox(
                          width: _iconCircleSize,
                          height: _iconCircleSize,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: _iconCircleSize,
                                height: _iconCircleSize,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: colors.blueLight.withValues(alpha: 0.08), shape: BoxShape.circle),
                                child: Icon(item.icon, size: 22, color: colors.blueLight),
                              ),
                              if (item.count > 0)
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                                    alignment: Alignment.center,
                                    // Blue badge (was red) per the latest design update.
                                    decoration: BoxDecoration(color: colors.blueLight, shape: BoxShape.circle),
                                    child: Text(
                                      '${item.count}',
                                      style: AppFont.interBold(fontSize: 10, color: Colors.white),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}