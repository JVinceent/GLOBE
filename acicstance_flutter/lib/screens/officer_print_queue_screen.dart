import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories/officer_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import '../widgets/status_pill.dart';

/// The officer's print desk (B3, D4): today's open print jobs, live. Open
/// the student's file, then move it along queued → printing → ready →
/// completed. Completing awards the student's points server-side.
///
/// Reached from Profile, shown only to officers; the server enforces the
/// role on every read and action (`is_officer()`), so hiding the entry is
/// convenience, not security. Laid out to also work on the desk PC's web
/// build. The full officer console is B5.
class OfficerPrintQueueScreen extends StatefulWidget {
  const OfficerPrintQueueScreen({super.key, required this.onBack, this.openUrl = _launch});

  final VoidCallback onBack;

  /// Injectable for tests (no platform browser there).
  final Future<bool> Function(Uri url) openUrl;

  static Future<bool> _launch(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  State<OfficerPrintQueueScreen> createState() => _OfficerPrintQueueScreenState();
}

class _OfficerPrintQueueScreenState extends State<OfficerPrintQueueScreen> {
  late final Stream<void> _changes = context.read<OfficerRepository>().changes();

  /// Request ids with an action in flight, so a double tap can't send two.
  final _busy = <String>{};

  static String _actionLabel(RequestState next) => switch (next) {
    RequestState.inProgress => 'Start printing',
    RequestState.ready => 'Mark ready for pickup',
    RequestState.completed => 'Picked up — complete',
    _ => next.label,
  };

  static String _doneMessage(OfficerPrintJob job, RequestState next) => switch (next) {
    RequestState.inProgress => 'Now printing ${job.ticketNumber}.',
    RequestState.ready => '${job.ticketNumber} is ready for pickup.',
    RequestState.completed => '${job.ticketNumber} completed — points awarded.',
    _ => '${job.ticketNumber} updated.',
  };

  Future<void> _advance(OfficerPrintJob job) async {
    final next = job.state.nextPrintStep;
    if (next == null || _busy.contains(job.requestId)) return;
    final repo = context.read<OfficerRepository>();
    setState(() => _busy.add(job.requestId));
    try {
      if (!await confirmAppAction(
        context,
        title: '${_actionLabel(next)}?',
        description: 'Update print ticket ${job.ticketNumber} for ${job.studentName}.',
        actionLabel: switch (next) {
          RequestState.inProgress => 'Start printing',
          RequestState.ready => 'Mark ready',
          RequestState.completed => 'Complete ticket',
          _ => 'Update ticket',
        },
      ) || !mounted) {
        return;
      }
      await repo.advance(job.requestId, next);
      if (mounted) {
        await showAppMessage(context, title: 'Print ticket updated', description: _doneMessage(job, next), actionLabel: 'Done');
      }
    } on RequestException catch (e) {
      if (e.failure == RequestFailure.unknown) {
        FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'officer'));
      }
      if (mounted) await showAppMessage(context, title: 'Couldn’t update the print ticket', description: e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(job.requestId));
    }
  }

  Future<void> _openFile(OfficerPrintJob job) async {
    final repo = context.read<OfficerRepository>();
    try {
      final url = await repo.fileUrl(job);
      if (!mounted) return;
      if (!await widget.openUrl(url) && mounted) {
        await showAppMessage(context, title: 'Couldn’t open the file', description: 'This device couldn’t open the print attachment.');
      }
    } on RequestException catch (e) {
      if (mounted) await showAppMessage(context, title: 'Couldn’t open the file', description: e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Profile'),
                const SizedBox(width: 12),
                Text('Print queue', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          LoadBuilder<List<OfficerPrintJob>>(
            load: context.read<OfficerRepository>().printQueue,
            reloadOn: _changes,
            builder: (context, jobs) {
              if (jobs.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  child: const EmptyState(title: 'No print jobs waiting', subtitle: 'New requests appear here live.'),
                );
              }
              final sections = <(String, List<OfficerPrintJob>)>[
                ('Printing', [for (final j in jobs) if (j.state == RequestState.inProgress) j]),
                ('In queue', [for (final j in jobs) if (j.state == RequestState.queued) j]),
                ('Ready for pickup', [for (final j in jobs) if (j.state == RequestState.ready) j]),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (title, list) in sections)
                    if (list.isNotEmpty) ...[
                      SectionHeader(title: '$title (${list.length})', variant: SectionHeaderVariant.small),
                      for (final job in list)
                        _JobCard(
                          job: job,
                          busy: _busy.contains(job.requestId),
                          actionLabel: job.state.nextPrintStep == null ? null : _actionLabel(job.state.nextPrintStep!),
                          onAdvance: () => _advance(job),
                          onOpenFile: () => _openFile(job),
                        ),
                    ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.busy,
    required this.actionLabel,
    required this.onAdvance,
    required this.onOpenFile,
  });

  final OfficerPrintJob job;
  final bool busy;
  final String? actionLabel;
  final VoidCallback onAdvance;
  final VoidCallback onOpenFile;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final d = job.job;

    return AppCard(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.ticketNumber,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
              StatusPill(
                data: StatusPillData(
                  label: job.state.label.toUpperCase(),
                  type: switch (job.state) {
                    RequestState.ready => StatusType.positive,
                    RequestState.inProgress => StatusType.attention,
                    _ => StatusType.informational,
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [job.studentName, job.srCode, job.refCode].nonNulls.join(' · '),
            style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textSecondary),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onOpenFile,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.description_outlined, size: 18, color: colors.blueLight),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      d.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight),
                    ),
                  ),
                  Text('Open', style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.blueLight)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${d.summary} · ${d.quality} · ${d.arrangement} · ${d.pagesLabel}',
            style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
          ),
          Text(
            'Total ₱${d.total.toStringAsFixed(2)}',
            style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textPrimary),
          ),
          if (actionLabel case final label?) ...[
            const SizedBox(height: 14),
            AppButton(label: label, loading: busy, onPressed: onAdvance),
          ],
        ],
      ),
    );
  }
}
