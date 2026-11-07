import 'package:flutter/material.dart';
import '../../content/stock.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stepper.dart';

/// Ports the same redesigned row School Supplies/Hygiene use — a checkbox
/// (checking = adding to the cart, unchecking = removing it) instead of a
/// separate icon + per-item action pill ('Borrow'/'Receive'), one compact
/// line (name + availability on the left, quantity stepper on the right).
/// The per-item action verb distinction (physical "Borrow" vs digital
/// "Receive") is intentionally dropped from the row itself for full visual
/// consistency with the other two screens — it still lives on in the
/// cart's "Request to Borrow" label and the completion toast wording,
/// which stay screen-specific.
class ReviewerHubItemRow extends StatelessWidget {
  const ReviewerHubItemRow({
    super.key,
    required this.item,
    required this.qty,
    required this.added,
    required this.onChangeQty,
    required this.onToggleAdded,
    this.isLast = false,
  });

  final ResourceItem item;
  final int qty;
  final bool added;
  final ValueChanged<int> onChangeQty;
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
            ? '${item.avail} available \u00b7 Low stock'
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