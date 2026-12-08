import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import '../widgets/status_pill.dart';
import 'inventory/actions.dart';
import 'inventory/detail_row.dart';
import 'inventory/icons.dart' show InfoIcon;
import 'inventory/proto_note.dart';
import '../data/repositories/request_repository.dart';
import '../state/auth_store.dart';
import 'resource_request/submit_items.dart';

/// Phase 10 — Inventory Item Detail.
///
/// Ports INDEX.HTML's `openItemDetail()` (~line 3409): status pill, info
/// text, a key/value detail list (Status/Quantity/Slots/Current
/// queue/Next availability — each row conditional on the field being
/// present, all four independently, unlike Category Detail's list-card
/// "next line" which only shows one of `next`/`queue`), an "unavailable"
/// explanation banner whose copy depends on whether the category is a
/// service (slots/application) or physical stock, and the action CTA
/// (`invPerformAction()`), via acicstance-app's `app/screens/ItemDetail.tsx`.
/// Borrow / Request send a real one-item request (B4); the other actions are
/// still use the prototype’s informational dialogs.
///
/// Looked up by `{categoryId, itemName}` rather than passed the whole
/// object (route params must be serializable) — [item] here is resolved by
/// the router the same way the source resolves it: against the category's
/// `items`/`materials`/`slots`, or synthesized from `summary` when
/// `itemName` matches `summary.title` (mirrors the source's
/// `Object.assign({name:summary.title,...}, summary)`).
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.item,
    required this.isService,
    required this.onBack,
    this.categoryId,
  });

  /// The owning category — Reserve needs it (B4 part 2).
  final String? categoryId;

  final InventoryItem item;

  /// True when the owning category's `kind` is `slots` or `application` —
  /// selects which "unavailable" copy to show.
  final bool isService;
  final VoidCallback onBack;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  bool _busy = false;

  InventoryItem get item => widget.item;

  Future<void> _act() async {
    if (_busy) return;
    final action = item.action;
    if (isItemRequestAction(action)) {
      setState(() => _busy = true);
      try {
        await submitItemRequest(
          context,
          [ItemRequestLine(itemId: item.id ?? item.name, name: item.name, qty: 1)],
          successMessage: inventoryActionMessage(action, item.name),
        );
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }
    final categoryId = widget.categoryId;
    final reserve = isReserveAction(action) && categoryId != null;
    if (!reserve && !isWatchAction(action)) {
      await showUnavailableFeature(context, action.label);
      return;
    }
    // Guests browse only (BACKEND.md D3).
    if (context.read<AuthStore>().currentUser?.guest ?? false) {
      await showAppMessage(context, title: 'Sign in required', description: 'Use your student account to ${reserve ? 'reserve a slot' : 'request availability updates'}.');
      return;
    }
    final repo = context.read<RequestRepository>();
    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: reserve ? '${action.label}?' : 'Get availability updates?',
        description: reserve ? 'Book the next available slot for ${item.name}.' : 'Register for updates about ${item.name}.',
        actionLabel: reserve ? 'Reserve slot' : 'Notify me',
      ) || !mounted) {
        return;
      }
      String? slotTime;
      if (reserve) {
        // A tutoring subject books its own slots; the summary books the category's.
        final r = await repo.reserveSlot(
          categoryId: categoryId,
          itemId: action == InventoryAction.reserve ? item.id : null,
        );
        slotTime = formatSlotTime(r.startsAt);
      } else {
        await repo.watchItem(item.id ?? item.name);
      }
      if (mounted) {
        await showAppMessage(
          context,
          title: reserve ? 'Slot reserved' : 'Availability request saved',
          description: inventoryActionMessage(action, item.name, slotTime: slotTime),
          actionLabel: 'Done',
        );
      }
    } on RequestException catch (e) {
      if (e.failure == RequestFailure.unknown) {
        FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'inventory'));
      }
      if (mounted) {
        await showAppMessage(context, title: reserve ? 'Couldn’t reserve a slot' : 'Couldn’t save your request', description: e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final isService = widget.isService;
    final onBack = widget.onBack;

    final rows = <(String, String)>[
      ('Status', item.status.label),
      if (item.sub != null) ('Quantity / Slots', item.sub!),
      if (item.queue != null) ('Current queue', item.queue!),
      if (item.next != null) ('Next availability', item.next!),
    ];

    final unavailableNote = item.status.type == StatusType.unavailable
        ? (isService
            ? 'No slots available right now. You can check back later or view the next available schedule.'
            : 'Currently unavailable. You can check back later — availability will be updated when items are returned or new stock becomes available.')
        : null;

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
                AppBackButton(onPressed: onBack, semanticLabel: 'Back'),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.name,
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
                Align(alignment: Alignment.centerLeft, child: StatusPill(data: item.status)),
                const SizedBox(height: 16),
                Text(
                  item.info,
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 16),
                DetailList(rows: rows),
                if (unavailableNote != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: colors.blueLight.withValues(alpha: 0.1),
                      border: Border.all(color: colors.blueLight.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(padding: const EdgeInsets.only(top: 1), child: InfoIcon(color: colors.blueLight)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            unavailableNote,
                            style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.blueLight)
                                .copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                AppButton(label: item.action.label, loading: _busy, onPressed: _act),
                const SizedBox(height: 16),
                const Center(child: ProtoNote()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
