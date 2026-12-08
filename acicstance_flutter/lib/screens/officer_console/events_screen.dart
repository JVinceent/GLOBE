import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/officer_repository.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_builder.dart';
import '../../widgets/profile_row.dart';
import 'console_page.dart';
import 'content_form.dart';

/// Events (B5 part 2): add, edit, hide or delete what Home → Events shows.
/// Hidden events stay here for later; students never see them.
class OfficerEventsScreen extends StatefulWidget {
  const OfficerEventsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerEventsScreen> createState() => _OfficerEventsScreenState();
}

class _OfficerEventsScreenState extends State<OfficerEventsScreen> {
  int _version = 0;

  Future<void> _open([EventDraft? event]) async {
    final repo = context.read<OfficerRepository>();
    final result = await showConsoleSheet<ContentFormResult<EventDraft>>(
      context,
      title: event == null ? 'New event' : 'Edit event',
      builder: (_) => _EventForm(event: event),
    );
    if (result == null || !mounted) return;
    final ok = switch (result) {
      ContentSaved(:final value) => await runConsoleAction(
        context,
        () => repo.saveEvent(value),
        title: 'Save this event?',
        actionLabel: 'Save event',
        description: value.isPublished ? 'Show “${value.name}” to students.' : 'Save “${value.name}” as hidden.',
        successTitle: 'Event saved',
        successDescription: value.isPublished ? '“${value.name}” is live.' : '“${value.name}” is hidden.',
      ),
      ContentDeleted() => await _delete(repo, event!),
    };
    if (ok && mounted) setState(() => _version++);
  }

  Future<bool> _delete(OfficerRepository repo, EventDraft event) => runConsoleAction(
    context,
    () => repo.deleteEvent(event.id!),
    title: 'Delete this event?',
    actionLabel: 'Delete event',
    description: '“${event.name}” will be removed from the events list.',
    successTitle: 'Event deleted',
    successDescription: '“${event.name}” was removed from the events list.',
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return ConsolePage(
      title: 'Events',
      onBack: widget.onBack,
      action: TextButton.icon(onPressed: _open, icon: const Icon(Icons.add), label: const Text('Add event')),
      child: LoadBuilder<List<EventDraft>>(
        key: ValueKey(_version),
        load: context.read<OfficerRepository>().consoleEvents,
        builder: (context, events) => events.isEmpty
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: const EmptyState(title: 'No events yet', subtitle: 'Add one — it shows on Home → Events.'),
              )
            : AppCard(
                margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, e) in events.indexed)
                      ProfileRow(
                        icon: Icon(
                          e.isPublished ? Icons.event_outlined : Icons.visibility_off_outlined,
                          size: 20,
                          color: e.isPublished ? colors.blueLight : colors.textTertiary,
                        ),
                        title: e.name,
                        subtitle: '${e.dateLabel} · ${e.location}${e.isPublished ? '' : ' · Hidden'}',
                        onPressed: () => _open(e),
                        isLast: i == events.length - 1,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _EventForm extends StatefulWidget {
  const _EventForm({this.event});

  final EventDraft? event;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  late final _name = TextEditingController(text: widget.event?.name);
  late final _badge = TextEditingController(text: widget.event?.badge ?? 'CICS');
  late final _date = TextEditingController(text: widget.event?.dateLabel);
  late final _time = TextEditingController(text: widget.event?.timeLabel ?? 'Time TBA');
  late final _location = TextEditingController(text: widget.event?.location ?? 'Location TBA');
  late final _description = TextEditingController(text: widget.event?.description);
  late bool _published = widget.event?.isPublished ?? true;
  bool _showErrors = false;

  @override
  void dispose() {
    for (final c in [_name, _badge, _date, _time, _location, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final missing = [_name, _badge, _date, _time, _location, _description].any((c) => c.text.trim().isEmpty);
    if (missing) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.of(context).pop(
      ContentSaved(
        EventDraft(
          id: widget.event?.id,
          name: _name.text.trim(),
          badge: _badge.text.trim(),
          dateLabel: _date.text.trim(),
          timeLabel: _time.text.trim(),
          location: _location.text.trim(),
          description: _description.text.trim(),
          isPublished: _published,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ContentForm(
      fields: [
        ContentField(controller: _name, label: 'Event name', showError: _showErrors),
        ContentField(controller: _badge, label: 'Tag (e.g. CICS, Seminar)', showError: _showErrors),
        ContentField(controller: _date, label: 'Date (e.g. August 20, 2026)', showError: _showErrors),
        ContentField(controller: _time, label: 'Time', showError: _showErrors),
        ContentField(controller: _location, label: 'Place', showError: _showErrors),
        ContentField(controller: _description, label: 'Description', showError: _showErrors, lines: 4),
      ],
      published: _published,
      onPublishedChanged: (v) => setState(() => _published = v),
      onSave: _save,
      onDelete: widget.event == null ? null : () => Navigator.of(context).pop(const ContentDeleted<EventDraft>()),
    );
  }
}
