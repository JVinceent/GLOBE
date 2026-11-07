import 'package:flutter/material.dart';
import '../../content/stock.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stepper.dart';
 
/// Redesigned per request: the item's icon is dropped in favor of a
/// checkbox (checking = adding it to the cart, unchecking = removing it),
/// and the row is one compact line — name + availability on the left,
/// quantity stepper on the right — instead of the old two-line layout with
/// a separate "Add Item"/"Unavailable" pill underneath the stepper.
///
/// Unlike the old row, the stepper here is only locked when the item is
/// genuinely out of stock — checking the box no longer freezes it, so
/// quantity can still be adjusted from this list after selecting, not just
/// from the cart screen.
class SupplyItemRow extends StatelessWidget {
  const SupplyItemRow({
    super.key,
    required this.item,
    required this.qty,
    required this.added,
    required this.onChangeQty,
    required this.onToggleAdded,
    this.isLast = false,
  });
 
  final SchoolSupplyItem item;
  final int qty;
  final bool added;
 
  /// delta is +1 or -1, matching the source's `onChangeQty(delta)` shape.
  final ValueChanged<int> onChangeQty;
 
  /// Checkbox tap — true when checking (add to cart), false when
  /// unchecking (remove from cart).
  final ValueChanged<bool> onToggleAdded;
  final bool isLast;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final outOfStock = item.avail == 0;
 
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
          _Checkbox(checked: added, disabled: outOfStock, onChanged: onToggleAdded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                const SizedBox(height: 3),
                Text(statusLabel, style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: statusColor)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppStepper(
            value: qty,
            min: outOfStock ? qty : 1,
            max: outOfStock ? qty : item.avail,
            onChanged: (n) => onChangeQty(n > qty ? 1 : -1),
          ),
        ],
      ),
    );
  }
}
 
class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.checked, required this.disabled, required this.onChanged});
 
  final bool checked;
  final bool disabled;
  final ValueChanged<bool> onChanged;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    return Opacity(
      opacity: disabled ? 0.35 : 1,
      child: Semantics(
        button: true,
        checked: checked,
        label: 'Select item',
        child: GestureDetector(
          onTap: disabled ? null : () => onChanged(!checked),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: checked ? colors.blueLight : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: checked ? colors.blueLight : colors.border, width: 1.6),
            ),
            child: checked ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
          ),
        ),
      ),
    );
  }
}