import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';

/// Phase 15 — Event Detail.
///
/// Ports INDEX.HTML's `#eventDetailView` (~line 1631)/`openEventDetail()`
/// (~line 3528-3546): badge, description, and a Date/Time/Location row
/// list, ending in the source's own placeholder disclaimer ("Event details
/// shown are examples for this prototype — real schedules and locations
/// come later."), via acicstance-app's `app/screens/EventDetail.tsx`. The
/// title is dynamic (unlike every other drill-down screen's static header
/// title).
///
/// Reachable two ways with genuinely DIFFERENT return behavior, per
/// Migration.md — [fromList]: `true` when opened from the All Events list
/// (closes back to that list — a plain pop, since Events List is
/// guaranteed the immediate stack parent then), `false` when opened
/// directly from Home's "Check This Out" row (closes back to Home via
/// `context.go(AppRoutes.home)`, clearing the whole stack). This is the
/// INVERSE of the `fromHome` pattern Phases 13/14 use (there, `true` means
/// "go to Home"; here `true` means "go to the list") — the router passes
/// two distinct callbacks ([onBackToList]/[onBackToHome]) rather than one
/// generic "back", so this screen never has to know which navigation
/// primitive each target actually needs.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.fromList,
    required this.onBackToList,
    required this.onBackToHome,
  });

  final EventItem event;
  final bool fromList;
  final VoidCallback onBackToList;
  final VoidCallback onBackToHome;

  void _handleBack() {
    if (fromList) {
      onBackToList();
    } else {
      onBackToHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: _handleBack),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    event.name,
                    style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0x1F38C4F0),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x4038C4F0)),
                  ),
                  child: Text(
                    event.badge.toUpperCase(),
                    style: AppFont.interBold(fontSize: 10, color: colors.blueLight).copyWith(letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  event.desc,
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: theme.shadows.card,
                  ),
                  child: Column(
                    children: [
                      _DetailRow(k: 'Date', v: event.date, isLast: false),
                      _DetailRow(k: 'Time', v: event.time, isLast: false),
                      _DetailRow(k: 'Location', v: event.location, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Event details shown are examples for this prototype — real schedules and locations come later.',
                  style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.k, required this.v, required this.isLast});

  final String k;
  final String v;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: isLast ? null : BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)),
          Text(v, style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.textPrimary)),
        ],
      ),
    );
  }
}
