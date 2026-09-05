import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
 
/// New floating overlay bar, replacing the old always-rendered
/// `SelectedItemsCard` that sat inline at the bottom of the scrollable
/// list (which required scrolling all the way down to see or act on your
/// selection). This instead sits pinned to the bottom of the viewport —
/// visible regardless of scroll position — and only appears once at least
/// one item is selected. Tapping "View Items" opens the dedicated cart
/// screen.
class SelectedItemsBar extends StatelessWidget {
  const SelectedItemsBar({super.key, required this.count, required this.onViewItems});
 
  final int count;
  final VoidCallback onViewItems;
 
  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
 
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onViewItems,
        child: Container(
          padding: EdgeInsets.only(
            left: AppSpacing.xxl,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: AppSpacing.lg + bottomInset,
          ),
          decoration: BoxDecoration(
            color: colors.blueDeep,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), offset: const Offset(0, -4), blurRadius: 16)],
          ),
          child: Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                padding: const EdgeInsets.symmetric(horizontal: 7),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadii.pill)),
                child: Text('$count', style: AppFont.poppinsBold(fontSize: AppFontSize.sm, color: colors.blueDeep)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${count == 1 ? 'item' : 'items'} selected',
                  style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: Colors.white),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('View Items', style: AppFont.interBold(fontSize: AppFontSize.base, color: Colors.white)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 18, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}