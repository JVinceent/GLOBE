import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/fixtures.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'resource_request/resource_cart.dart';
import 'resource_request/resource_item_row.dart';
import 'resource_request/resource_request_controller.dart';

/// Phase 13 — Hygiene Essentials Granting.
///
/// Ports INDEX.HTML's `#hygieneGrantingView` (~line 1457): the same compact
/// granting layout/behavior as School Supplies (Add Item -> ✓ Added -> cart
/// -> Continue to Request), just a single list — no Granting/Borrowing tabs
/// needed here (`renderHgList()`/`renderHgCart()`, ~line 2573-2658, ported
/// via the shared [ResourceRequestController]/[ResourceItemRow]/
/// [ResourceCart] this phase builds for both Hygiene and Reviewer Hub), via
/// acicstance-app's `app/screens/Hygiene.tsx`.
///
/// Reachable two ways — Home's Services carousel ("Hygiene Kits") and
/// Inventory ("Hygiene Essentials Granting") — so the back button has to
/// remember which one to return to ([fromHome]). The source's
/// `showShellView('homeView','navHome')` unconditionally lands on Home when
/// `fromHome`, regardless of how many screens are actually on top of it —
/// [onBackToHome] (wired to `context.go(AppRoutes.home)` by the router,
/// which clears the whole go_router stack) reproduces that "always land on
/// Home" semantics, the idiomatic Flutter equivalent of RN's `popToTop()`.
/// When NOT `fromHome`, Inventory is guaranteed to be the immediate stack
/// parent (it's the only entry point that ever passes `fromHome: false`,
/// see `inventory_screen.dart`'s routing), so [onBack] (a plain pop) is
/// correct there. The back button's semantic label is "Back to Inventory"
/// literally, regardless of `fromHome` — preserved as static text rather
/// than switched to "Back to Home" when `fromHome` is true, matching the
/// source exactly (it never updates this label dynamically either).
class HygieneScreen extends StatefulWidget {
  const HygieneScreen({super.key, required this.fromHome, required this.onBack, required this.onBackToHome});

  final bool fromHome;
  final VoidCallback onBack;
  final VoidCallback onBackToHome;

  @override
  State<HygieneScreen> createState() => _HygieneScreenState();
}

class _HygieneScreenState extends State<HygieneScreen> {
  final _controller = ResourceRequestController();
  final _listKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.fromHome) {
      widget.onBackToHome();
    } else {
      widget.onBack();
    }
  }

  void _handleContinue() {
    final n = _controller.addedNames.length;
    context.read<ToastStore>().show(
          'Request sent for $n item type${n == 1 ? '' : 's'} — pick up at the CICS help desk.',
          ToastType.success,
        );
    _controller.reset();
  }

  void _scrollToList() {
    final ctx = _listKey.currentContext;
    if (ctx == null) return;
    final reducedMotion = MediaQuery.of(ctx).disableAnimations;
    Scrollable.ensureVisible(
      ctx,
      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final addedNames = _controller.addedNames;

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
                    AppBackButton(onPressed: _handleBack, semanticLabel: 'Back to Inventory'),
                    const SizedBox(width: 12),
                    Text(
                      'Hygiene Essentials Granting',
                      style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hygiene kit distribution',
                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      key: _listKey,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HYGIENE ESSENTIALS',
                          style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            boxShadow: AppTheme.of(context).shadows.card,
                          ),
                          child: Column(
                            children: [
                              for (final (i, item) in hgItems.indexed)
                                ResourceItemRow(
                                  item: item,
                                  qty: _controller.getQty(item.name, item.avail),
                                  added: _controller.added[item.name] ?? false,
                                  onChangeQty: (delta) => _controller.changeBrowseQty(item.name, item.avail, delta),
                                  onAdd: () => _controller.addItem(item.name),
                                  isLast: i == hgItems.length - 1,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ResourceCart(
                      items: hgItems,
                      addedNames: addedNames,
                      qty: _controller.qty,
                      continueLabel: 'Continue to Request →',
                      onChangeQty: (name, delta) =>
                          _controller.changeCartQty(name, hgItems.firstWhere((it) => it.name == name).avail, delta),
                      onRemove: _controller.removeItem,
                      onAddAnother: _scrollToList,
                      onContinue: _handleContinue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
