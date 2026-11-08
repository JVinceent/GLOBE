import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/back_button.dart';
import '../../widgets/screen.dart';

ResourceItem? _findByName(List<ResourceItem> items, String name) {
  for (final item in items) {
    if (item.name == name) return item;
  }
  return null;
}

/// Ports the same dedicated "View Items" screen School Supplies/Hygiene
/// use. No mode toggle — the continue label is fixed to 'Request to
/// Borrow', matching School Supplies' own Borrowing-mode wording since
/// Reviewer Hub is conceptually the same loan-and-return flow.
class ReviewerHubCartScreen extends StatefulWidget {
  const ReviewerHubCartScreen({
    super.key,
    required this.items,
    required this.addedNames,
    required this.qty,
    required this.onChangeQty,
    required this.onRemove,
    required this.onContinue,
  });

  final List<ResourceItem> items;
  final List<String> addedNames;
  final Map<String, int> qty;
  final void Function(String name, int delta) onChangeQty;
  final ValueChanged<String> onRemove;
  /// Sends the request; resolves to whether it went through. The screen
  /// stays open (cart intact) when it didn't, so the student can fix it.
  final Future<bool> Function() onContinue;

  @override
  State<ReviewerHubCartScreen> createState() => _ReviewerHubCartScreenState();
}

class _ReviewerHubCartScreenState extends State<ReviewerHubCartScreen> {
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
                Expanded(child: AppButton(label: 'Request to Borrow', loading: _busy, onPressed: _requestItems)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
            child: Text('\u2212', style: AppFont.interBold(fontSize: 17, color: colors.textPrimary).copyWith(height: 1)),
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