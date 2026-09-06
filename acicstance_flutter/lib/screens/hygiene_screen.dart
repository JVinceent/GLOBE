import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/fixtures.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import '../widgets/service_card.dart';
import 'home/icons.dart';
import 'hygiene/cart_screen.dart';
import 'hygiene/item_row.dart';
import 'resource_request/resource_request_controller.dart';
import 'school_supplies/selected_items_bar.dart';

final _hygieneService = services.firstWhere((s) => s.id == 'hygiene');

/// Phase 13 — Hygiene Essentials Granting.
///
/// Redesigned to match School Supplies' selection flow exactly: each row
/// leads with a checkbox instead of an icon + "Add Item" pill, and the
/// cart is a floating [SelectedItemsBar] overlay leading to a dedicated
/// [HygieneCartScreen], reached via "View Items". State logic is unchanged
/// — still the shared [ResourceRequestController].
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

  void _setAdded(String name, bool value) {
    if (value) {
      _controller.addItem(name);
    } else {
      _controller.removeItem(name);
    }
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HygieneCartScreen(
          items: hgItems,
          addedNames: _controller.addedNames,
          qty: _controller.qty,
          onChangeQty: (name, delta) =>
              _controller.changeCartQty(name, hgItems.firstWhere((it) => it.name == name).avail, delta),
          onRemove: _controller.removeItem,
          onContinue: _handleContinue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final addedNames = _controller.addedNames;

        return Stack(
          children: [
            Screen(
              scroll: true,
              top: true,
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ServiceCard(
                    service: _hygieneService,
                    icon: serviceIcon('hygiene'),
                    variant: ServiceCardVariant.hero,
                    topOverlay: AppBackButton(onPressed: _handleBack, semanticLabel: 'Back to Inventory'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HYGIENE ESSENTIALS',
                              style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary)
                                  .copyWith(letterSpacing: 1),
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
                                    HygieneItemRow(
                                      item: item,
                                      qty: _controller.getQty(item.name, item.avail),
                                      added: _controller.added[item.name] ?? false,
                                      onChangeQty: (delta) => _controller.changeBrowseQty(item.name, item.avail, delta),
                                      onToggleAdded: (v) => _setAdded(item.name, v),
                                      isLast: i == hgItems.length - 1,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SelectedItemsBar(
                count: addedNames.length,
                onViewItems: _openCart,
              ),
            ),
          ],
        );
      },
    );
  }
}