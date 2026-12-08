import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/officer_repository.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_builder.dart';
import '../../widgets/stepper.dart';
import 'console_page.dart';

/// Slots (B5): open printing, binding and tutoring slots for students to
/// reserve (`reserve_slot`, B4). Only unbooked slots can be removed, so no
/// student loses a reservation.
class OfficerSlotsScreen extends StatefulWidget {
  const OfficerSlotsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerSlotsScreen> createState() => _OfficerSlotsScreenState();
}

class _OfficerSlotsScreenState extends State<OfficerSlotsScreen> {
  int _version = 0;

  Future<void> _add() async {
    final repo = context.read<OfficerRepository>();
    final targets = await repo.slotTargets();
    if (!mounted || targets.isEmpty) return;
    final slot = await showConsoleSheet<NewSlot>(
      context,
      title: 'Add slot',
      builder: (_) => _AddSlotForm(targets: targets),
    );
    if (slot == null || !mounted) return;
    final ok = await runConsoleAction(
      context,
      () => repo.addSlot(slot),
      title: 'Add this slot?',
      actionLabel: 'Add slot',
      description: 'Open ${slot.capacity} places starting ${formatConsoleTime(slot.startsAt)}.',
      successTitle: 'Slot added',
      successDescription: 'Students can now reserve this slot.',
    );
    if (ok && mounted) setState(() => _version++);
  }

  Future<void> _remove(SlotInfo slot) async {
    final repo = context.read<OfficerRepository>();
    final ok = await runConsoleAction(
      context,
      () => repo.removeSlot(slot.id),
      title: 'Remove this slot?',
      actionLabel: 'Remove slot',
      description: 'Remove the slot starting ${formatConsoleTime(slot.startsAt)}.',
      successTitle: 'Slot removed',
      successDescription: 'Students can no longer reserve this slot.',
    );
    if (ok && mounted) setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return ConsolePage(
      title: 'Slots',
      onBack: widget.onBack,
      action: TextButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Add slot')),
      child: LoadBuilder<List<SlotInfo>>(
        key: ValueKey(_version),
        load: context.read<OfficerRepository>().upcomingSlots,
        builder: (context, slots) {
          if (slots.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: const EmptyState(
                title: 'No upcoming slots',
                subtitle: 'Add one — Inventory shows FULL until there are open slots.',
              ),
            );
          }
          return AppCard(
            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, s) in slots.indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: i < slots.length - 1
                        ? BoxDecoration(border: Border(bottom: BorderSide(color: colors.border)))
                        : null,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.label, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                              Text(
                                '${formatConsoleTime(s.startsAt)} · ${s.booked}/${s.capacity} booked',
                                style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                              ),
                            ],
                          ),
                        ),
                        if (s.removable)
                          IconButton(
                            tooltip: 'Remove slot',
                            onPressed: () => _remove(s),
                            icon: Icon(Icons.delete_outline, color: colors.error),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AddSlotForm extends StatefulWidget {
  const _AddSlotForm({required this.targets});

  final List<SlotTarget> targets;

  @override
  State<_AddSlotForm> createState() => _AddSlotFormState();
}

class _AddSlotFormState extends State<_AddSlotForm> {
  late SlotTarget _target = widget.targets.first;
  DateTime _day = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  int _minutes = 60;
  int _capacity = 4;

  DateTime get _start => DateTime(_day.year, _day.month, _day.day, _time.hour, _time.minute);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final label = AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<SlotTarget>(
          initialValue: _target,
          decoration: const InputDecoration(labelText: 'For', border: OutlineInputBorder()),
          items: [for (final t in widget.targets) DropdownMenuItem(value: t, child: Text(t.label))],
          onChanged: (t) => setState(() => _target = t ?? _target),
        ),
        SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          icon: const Icon(Icons.schedule),
          label: Text(formatConsoleTime(_start)),
          onPressed: () async {
            final now = DateTime.now();
            final day = await showDatePicker(
              context: context,
              initialDate: _day,
              firstDate: DateUtils.dateOnly(now),
              lastDate: now.add(const Duration(days: 120)),
              confirmText: 'Set date',
            );
            if (day == null || !context.mounted) return;
            final time = await showTimePicker(context: context, initialTime: _time, confirmText: 'Set time');
            setState(() {
              _day = day;
              if (time != null) _time = time;
            });
          },
        ),
        SizedBox(height: AppSpacing.md),
        Text('Length', style: label),
        SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 8,
          children: [
            for (final m in const [30, 60, 90, 120])
              ChoiceChip(label: Text('$m min'), selected: _minutes == m, onSelected: (_) => setState(() => _minutes = m)),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: Text('Students per slot', style: label)),
            AppStepper(value: _capacity, min: 1, max: 50, onChanged: (v) => setState(() => _capacity = v)),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Add slot',
          onPressed: _start.isAfter(DateTime.now())
              ? () => Navigator.of(context).pop(NewSlot(target: _target, startsAt: _start, minutes: _minutes, capacity: _capacity))
              : null,
        ),
      ],
    );
  }
}
