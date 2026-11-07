import 'package:flutter/material.dart';
import '../../content/stock.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stepper.dart';
import 'icons.dart';

/// Ports `.ss-item-row` (~line 804, template shared verbatim by
/// `renderHgList()`/`renderRhList()`, ~line 2574/2735 of INDEX.HTML) — the
/// same row shape School Supplies' `SupplyItemRow` (Phase 12) uses,
/// generalized here since this phase builds the shared system Hygiene AND
/// Reviewer Hub both consume, via acicstance-app's `app/screens/
/// resourceRequest/ResourceItemRow.tsx`. The only real difference from
/// Phase 12's version: the CTA verb and added-label are per-item
/// ([ResourceItem.action]/[ResourceItem.addedLabel], Reviewer Hub's
/// 'Borrow'/'Receive'), defaulting to 'Add Item'/'✓ Added' when a fixture
/// doesn't set them (School Supplies/Hygiene style). Stepper locking
/// mirrors Phase 12's `SupplyItemRow` exactly: pinning `min`/`max` to the
/// current quantity when out of stock or already added lets [AppStepper]'s
/// own bounds-disabling do the rest.
class ResourceItemRow extends StatelessWidget {
  const ResourceItemRow({
    super.key,
    required this.item,
    required this.qty,
    required this.added,
    required this.onChangeQty,
    required this.onAdd,
    this.isLast = false,
  });

  final ResourceItem item;
  final int qty;
  final bool added;

  /// delta is +1 or -1, matching the source's `onChangeQty(delta)` shape.
  final ValueChanged<int> onChangeQty;
  final VoidCallback onAdd;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final outOfStock = item.avail == 0;
    final locked = outOfStock || added;
    final action = item.action ?? 'Add Item';
    final addedLabel = item.addedLabel ?? '✓ Added';

    final statusColor = outOfStock
        ? colors.error
        : item.avail <= lowStockThreshold
            ? colors.warning
            : colors.success;
    final statusLabel = outOfStock
        ? 'Out of stock'
        : item.avail <= lowStockThreshold
            ? '${item.avail} available · Low stock'
            : '${item.avail} available';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: isLast ? null : BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 22, height: 22, child: Center(child: resourceIcon(item.icon, colors.blueLight, size: 22))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                      const SizedBox(height: 3),
                      Text(statusLabel, style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppStepper(
                value: qty,
                min: locked ? qty : 1,
                max: locked ? qty : item.avail,
                onChanged: (n) => onChangeQty(n > qty ? 1 : -1),
              ),
              const SizedBox(height: 8),
              _addButton(colors, outOfStock, action, addedLabel),
            ],
          ),
        ],
      ),
    );
  }

  Widget _addButton(ThemeColors colors, bool outOfStock, String action, String addedLabel) {
    if (outOfStock) {
      return _Pill(
        borderColor: colors.textTertiary,
        child: Text('Unavailable', style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)),
      );
    }
    if (added) {
      return _Pill(
        borderColor: colors.success,
        fillColor: colors.success.withValues(alpha: 0.10),
        child: Text(addedLabel, style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.success)),
      );
    }
    return GestureDetector(
      onTap: onAdd,
      child: _Pill(
        borderColor: colors.blueLight,
        child: Text(action, style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.blueLight)),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.borderColor, required this.child, this.fillColor});

  final Color borderColor;
  final Color? fillColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: child,
    );
  }
}
