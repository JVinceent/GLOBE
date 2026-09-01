import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stepper.dart';

/// Local stand-in for `package:collection`'s `firstOrNull` — avoids adding
/// it as a direct dependency for one call site (same precedent as Phase
/// 10's `_firstWhereOrNull` in `router/app_router.dart`).
SchoolSupplyItem? _findByName(List<SchoolSupplyItem> items, String name) {
  for (final item in items) {
    if (item.name == name) return item;
  }
  return null;
}

/// Ports `renderSSCart()` (~line 2450 of INDEX.HTML) — the persistent
/// "Selected Items" section below the item list, via acicstance-app's
/// `app/screens/schoolSupplies/SelectedItemsCard.tsx`. Empty state
/// (`.ss-empty-note`) when nothing's been added yet; otherwise the review
/// card (`.ss-cart-card`) with a per-item quantity stepper, Remove, "+ Add
/// another item", and the mode-specific Continue button. Always rendered
/// (never conditionally unmounted from the layout) — matching the source's
/// own "persistent" comment (~line 1449) so the user always sees what's
/// picked and what's next.
class SelectedItemsCard extends StatelessWidget {
  const SelectedItemsCard({
    super.key,
    required this.mode,
    required this.items,
    required this.addedNames,
    required this.qty,
    required this.onChangeQty,
    required this.onRemove,
    required this.onAddAnother,
    required this.onContinue,
  });

  final SchoolSuppliesMode mode;
  final List<SchoolSupplyItem> items;
  final List<String> addedNames;
  final Map<String, int> qty;

  /// delta is +1 or -1, matching the source's `onChangeQty(name, delta)` shape.
  final void Function(String name, int delta) onChangeQty;
  final ValueChanged<String> onRemove;
  final VoidCallback onAddAnother;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    if (addedNames.isEmpty) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: colors.border, width: 1.5),
        ),
        child: Column(
          children: [
            Text(
              'No items selected yet',
              textAlign: TextAlign.center,
              style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Add items from the list above to create your request.',
              textAlign: TextAlign.center,
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
            ),
          ],
        ),
      );
    }

    final continueLabel = mode == SchoolSuppliesMode.granting ? 'Continue to Request →' : 'Continue to Borrow →';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'SELECTED ITEMS',
                style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.textTertiary).copyWith(letterSpacing: 1),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.blueLight, borderRadius: BorderRadius.circular(AppRadii.pill)),
                child: Text('${addedNames.length}', style: AppFont.poppinsBold(fontSize: 10, color: const Color(0xFF04101F))),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (i, name) in addedNames.indexed) ...[
            Builder(
              builder: (context) {
                final item = _findByName(items, name);
                final q = qty[name] ?? 1;
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: i < addedNames.length - 1
                      ? BoxDecoration(border: Border(bottom: BorderSide(color: colors.border)))
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(name, style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textPrimary)),
                      ),
                      const SizedBox(width: 10),
                      AppStepper(
                        value: q,
                        min: 1,
                        max: item?.avail ?? q,
                        onChanged: (n) => onChangeQty(name, n > q ? 1 : -1),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => onRemove(name),
                        child: Text(
                          'Remove',
                          style: AppFont.interSemiBold(fontSize: 10, color: colors.textTertiary),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          GestureDetector(
            onTap: onAddAnother,
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.border, width: 1.5),
              ),
              child: Text(
                '+ Add another item',
                textAlign: TextAlign.center,
                style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.blueLight),
              ),
            ),
          ),
          Container(margin: const EdgeInsets.symmetric(vertical: 14), height: 1, color: colors.border),
          AppButton(label: continueLabel, onPressed: onContinue),
        ],
      ),
    );
  }
}
