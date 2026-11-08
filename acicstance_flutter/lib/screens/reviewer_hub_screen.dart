import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/service_hero.dart';
import 'home/icons.dart';
import 'reviewer_hub/cart_screen.dart';
import 'reviewer_hub/item_row.dart';
import 'resource_request/resource_request_controller.dart';
import 'resource_request/submit_items.dart';
import 'school_supplies/selected_items_bar.dart';

/// Phase 13 — Reviewer Hub.
///
/// Redesigned to match School Supplies/Hygiene's selection flow exactly:
/// checkbox rows and a floating [SelectedItemsBar] leading to a dedicated
/// [ReviewerHubCartScreen]. State logic unchanged — still the shared
/// [ResourceRequestController]. Continue's toast wording still differs
/// from Hygiene/School Supplies ("resource type(s)" / "the CICS help desk
/// will process this shortly") — preserved verbatim.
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

  /// Last loaded item list — the cart needs it for availability. Only read
  /// after something is selected, which implies the list has loaded.
  List<ResourceItem> _items = const [];

  /// Stock moves live (B4): the list reloads quietly when it changes.
  late final Stream<void> _stockChanges = context.read<CatalogRepository>().inventoryChanges();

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

  Future<bool> _handleContinue() async {
    final n = _controller.addedNames.length;
    final sent = await submitItemRequest(
      context,
      _controller.linesFor(_items),
      successMessage: 'Request sent for $n resource type${n == 1 ? '' : 's'} — the CICS help desk will process this shortly.',
    );
    if (sent) _controller.reset();
    return sent;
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
        builder: (_) => ReviewerHubCartScreen(
          items: _items,
          addedNames: _controller.addedNames,
          qty: _controller.qty,
          onChangeQty: (name, delta) =>
              _controller.changeCartQty(name, _items.firstWhere((it) => it.name == name).avail, delta),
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
                  ServiceHero(
                    serviceId: 'reviewerHub',
                    icon: serviceIcon('reviewerHub'),
                    backButton: AppBackButton(onPressed: _handleBack),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Academic reviewers and study materials',
                          style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)
                              .copyWith(height: 1.55),
                        ),
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'REVIEWER HUB',
                              style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary)
                                  .copyWith(letterSpacing: 1),
                            ),
                            const SizedBox(height: 8),
                            LoadBuilder<List<ResourceItem>>(
                              load: context.read<CatalogRepository>().reviewerItems,
                              reloadOn: _stockChanges,
                              builder: (context, items) {
                                _items = items;
                                return Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(AppRadii.md),
                                boxShadow: AppTheme.of(context).shadows.card,
                              ),
                              child: Column(
                                children: [
                                  for (final (i, item) in items.indexed)
                                    ReviewerHubItemRow(
                                      item: item,
                                      qty: _controller.getQty(item.name, item.avail),
                                      added: _controller.added[item.name] ?? false,
                                      onChangeQty: (delta) => _controller.changeBrowseQty(item.name, item.avail, delta),
                                      onToggleAdded: (v) => _setAdded(item.name, v),
                                      isLast: i == items.length - 1,
                                    ),
                                ],
                              ),
                            );
                              },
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