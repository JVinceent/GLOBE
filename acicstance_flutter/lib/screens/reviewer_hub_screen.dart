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

/// Phase 13 — Reviewer Hub.
///
/// Ports INDEX.HTML's `#reviewerHubView` (~line 1476): the same compact
/// resource-borrowing layout as School Supplies/Hygiene, but each resource
/// carries its own action verb — 'Borrow' for physical materials, 'Receive'
/// for the one digital item (Recorded Lecture Access Codes / Links) — since
/// this isn't purely a granting flow (`renderRhList()`/`renderRhCart()`,
/// ~line 2734-2819, ported via the same shared [ResourceRequestController]/
/// [ResourceItemRow]/[ResourceCart] Hygiene uses), via acicstance-app's
/// `app/screens/ReviewerHub.tsx`. Continue's toast wording also differs
/// from Hygiene/School Supplies: "resource type(s)" and "the CICS help desk
/// will process this shortly" rather than "item type(s)" / "pick up at the
/// CICS help desk" (~line 2814) — preserved verbatim, not unified, since
/// the source itself keeps them distinct.
///
/// Reachable two ways — Home's Services carousel ("Reviewer Hub") and
/// Inventory — same two-entry-point back-navigation pattern as Hygiene
/// (see `hygiene_screen.dart`'s doc comment for the `fromHome`/`popToTop()`
/// rationale). The back button's semantic label is the source's plain,
/// static "Back" (~line 1478, `BackButton`'s own default) — no destination
/// noun, unlike Hygiene's "Back to Inventory" — preserved exactly, not
/// synthesized.
class ReviewerHubScreen extends StatefulWidget {
  const ReviewerHubScreen({super.key, required this.fromHome, required this.onBack, required this.onBackToHome});

  final bool fromHome;
  final VoidCallback onBack;
  final VoidCallback onBackToHome;

  @override
  State<ReviewerHubScreen> createState() => _ReviewerHubScreenState();
}

class _ReviewerHubScreenState extends State<ReviewerHubScreen> {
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
          'Request sent for $n resource type${n == 1 ? '' : 's'} — the CICS help desk will process this shortly.',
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
                    AppBackButton(onPressed: _handleBack),
                    const SizedBox(width: 12),
                    Text('Reviewer Hub', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic reviewers and study materials',
                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      key: _listKey,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REVIEWER HUB',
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
                              for (final (i, item) in rhItems.indexed)
                                ResourceItemRow(
                                  item: item,
                                  qty: _controller.getQty(item.name, item.avail),
                                  added: _controller.added[item.name] ?? false,
                                  onChangeQty: (delta) => _controller.changeBrowseQty(item.name, item.avail, delta),
                                  onAdd: () => _controller.addItem(item.name),
                                  isLast: i == rhItems.length - 1,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ResourceCart(
                      items: rhItems,
                      addedNames: addedNames,
                      qty: _controller.qty,
                      continueLabel: 'Continue to Borrow →',
                      onChangeQty: (name, delta) =>
                          _controller.changeCartQty(name, rhItems.firstWhere((it) => it.name == name).avail, delta),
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
