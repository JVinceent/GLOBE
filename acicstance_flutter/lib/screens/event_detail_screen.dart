import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/icon_button.dart';
import '../widgets/screen.dart';

/// Phase 15 — Event Detail.
///
/// Displays the event banner photo, category badge, title, description,
/// Date/Time/Location/Source details card, and a Share action in the top bar
/// (copies a shareable summary to clipboard).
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

  Future<void> _shareEvent(BuildContext context) async {
    final buffer = StringBuffer()
      ..writeln(event.name)
      ..writeln('${event.badge} · ${event.date}')
      ..writeln()
      ..writeln(event.desc)
      ..writeln()
      ..writeln('Date: ${event.date}')
      ..writeln('Time: ${event.time}')
      ..writeln('Location: ${event.location}');
    if (event.source != null && event.source!.isNotEmpty) {
      buffer.writeln('Source: ${event.source}');
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!context.mounted) return;
    try {
      context.read<ToastStore>().show('Event details copied to share.', ToastType.success);
    } on ProviderNotFoundException {
      // Standalone widget tests may pump EventDetailScreen without ToastStore.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final hasSource = event.source != null && event.source!.isNotEmpty;

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.md),
            child: Row(
              children: [
                AppBackButton(onPressed: _handleBack),
                const Spacer(),
                AppIconButton(
                  semanticLabel: 'Share event',
                  onPressed: () => _shareEvent(context),
                  child: Icon(Icons.share_outlined, size: 18, color: colors.blueLight),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (event.imageAsset != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(event.imageAsset!, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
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
                const SizedBox(height: 10),
                Text(
                  event.name,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary).copyWith(height: 1.25),
                ),
                const SizedBox(height: 10),
                Text(
                  event.desc,
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 16),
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
                      _DetailRow(k: 'Location', v: event.location, isLast: !hasSource),
                      if (hasSource) _DetailRow(k: 'Source', v: event.source!, isLast: true),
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
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
