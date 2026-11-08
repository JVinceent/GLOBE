import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/back_button.dart';
import '../../widgets/screen.dart';
import '../../widgets/stepper.dart';
 
SchoolSupplyItem? _findByName(List<SchoolSupplyItem> items, String name) {
  for (final item in items) {
    if (item.name == name) return item;
  }
  return null;
}
 
/// New dedicated "View Items" screen — replaces the old always-visible,
/// inline `SelectedItemsCard`. Reached from [SelectedItemsBar]; pushed with
/// `Navigator.push` rather than a new GoRouter route, since it's purely a
/// review step over the parent School Supplies screen's own in-progress
/// cart state, not an independently-linkable destination.
///
/// Keeps a local mirror of `qty`/`addedNames` so removing the last item (or
/// tapping Request Items) can immediately update what's on screen, while
/// still forwarding every change to the parent via the passed-in callbacks
/// so the browse list behind this screen reflects the same state once the
/// user goes back.
class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    required this.mode,
    required this.items,
    required this.addedNames,
    required this.qty,
    required this.onChangeQty,
    required this.onRemove,
    required this.onContinue,
  });
 
  final SchoolSuppliesMode mode;
  final List<SchoolSupplyItem> items;
  final List<String> addedNames;
  final Map<String, int> qty;
 
  /// delta is +1 or -1, matching the parent screen's `onChangeQty(name, delta)` shape.
  final void Function(String name, int delta) onChangeQty;
  final ValueChanged<String> onRemove;
  /// Sends the request; resolves to whether it went through. The screen
  /// stays open (cart intact) when it didn't, so the student can fix it.
  final Future<bool> Function() onContinue;
 
  @override
  State<CartScreen> createState() => _CartScreenState();
}
 
class _CartScreenState extends State<CartScreen> {
  late List<String> _addedNames = List.of(widget.addedNames);
  late Map<String, int> _qty = Map.of(widget.qty);
 
  void _changeQty(String name, int delta) {
    final avail = _findByName(widget.items, name)?.avail ?? 1;
    final next = ((_qty[name] ?? 1) + delta).clamp(1, avail == 0 ? 1 : avail);
    setState(() => _qty = {..._qty, name: next});
    widget.onChangeQty(name, delta);
  }
 
  void _remove(String name) {
    setState(() => _addedNames = _addedNames.where((n) => n != name).toList());
    widget.onRemove(name);
    if (_addedNames.isEmpty) Navigator.of(context).pop();
  }
 
  bool _busy = false;

  Future<void> _requestItems() async {
    if (_busy) return;
    setState(() => _busy = true);
    final sent = await widget.onContinue();
    if (!mounted) return;
    setState(() => _busy = false);
    if (sent) Navigator.of(context).pop();
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final continueLabel = widget.mode == SchoolSuppliesMode.granting ? 'Request Items' : 'Request to Borrow';
 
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
                AppBackButton(onPressed: () => Navigator.of(context).pop(), semanticLabel: 'Back to list'),
                const SizedBox(width: 12),
                Text('Selected Items', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                boxShadow: AppTheme.of(context).shadows.card,
              ),
              child: Column(
                children: [
                  for (final (i, name) in _addedNames.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: i < _addedNames.length - 1
                          ? BoxDecoration(border: Border(bottom: BorderSide(color: colors.border)))
                          : null,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                          ),
                          const SizedBox(width: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CartQtyControl(
                                value: _qty[name] ?? 1,
                                max: _findByName(widget.items, name)?.avail ?? 1,
                                onDecrease: () => _changeQty(name, -1),
                                onIncrease: () => _changeQty(name, 1),
                              ),
                              const SizedBox(width: 10),
                              _TrashButton(onPressed: () => _remove(name)),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Add more items',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(child: AppButton(label: continueLabel, loading: _busy, onPressed: _requestItems)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 
/// Quantity stepper for a cart row — same rounded-pill shape as
/// [AppStepper]. Removal is now its own separate, always-visible
/// [_TrashButton] next to this rather than swapped in for "-" at quantity
/// 1, so it's a persistent, explicit action rather than something that
/// only appears conditionally.
class _CartQtyControl extends StatelessWidget {
  const _CartQtyControl({
    required this.value,
    required this.max,
    required this.onDecrease,
    required this.onIncrease,
  });
 
  final int value;
  final int max;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final atMin = value <= 1;
    final atMax = value >= max;
 
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(AppRadii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(
            colors: colors,
            onPressed: atMin ? null : onDecrease,
            semanticLabel: 'Decrease quantity',
            child: Text('−', style: AppFont.interBold(fontSize: 17, color: colors.textPrimary).copyWith(height: 1)),
          ),
          SizedBox(
            width: 20,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
            ),
          ),
          _btn(
            colors: colors,
            onPressed: atMax ? null : onIncrease,
            semanticLabel: 'Increase quantity',
            child: Text('+', style: AppFont.interBold(fontSize: 17, color: colors.textPrimary).copyWith(height: 1)),
          ),
        ],
      ),
    );
  }
 
  Widget _btn({
    required ThemeColors colors,
    required VoidCallback? onPressed,
    required String semanticLabel,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Opacity(
        opacity: onPressed == null ? 0.35 : 1,
        child: Semantics(
          button: true,
          label: semanticLabel,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: onPressed,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(15)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
 
class _TrashButton extends StatelessWidget {
  const _TrashButton({required this.onPressed});
 
  final VoidCallback onPressed;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    return Semantics(
      button: true,
      label: 'Remove item',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.error.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(15)),
          child: Icon(Icons.delete_outline, size: 16, color: colors.error),
        ),
      ),
    );
  }
}