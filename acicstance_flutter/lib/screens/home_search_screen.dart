import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/search_field.dart';
import '../widgets/status_pill.dart';
import 'home/icons.dart';

class _SearchCatalog {
  const _SearchCatalog({required this.services, required this.categories, required this.events});

  final List<Service> services;
  final List<InventoryCategory> categories;
  final List<EventItem> events;
}

class _MatchedItem {
  const _MatchedItem({required this.category, required this.item});

  final InventoryCategory category;
  final InventoryItem item;
}

/// Global search across Services, Inventory items, and Events/Announcements.
/// Backed solely by [CatalogRepository] so fixture and Supabase modes behave
/// identically without extra endpoints.
class HomeSearchScreen extends StatefulWidget {
  const HomeSearchScreen({
    super.key,
    required this.onBack,
    required this.onOpenService,
    required this.onOpenItem,
    required this.onOpenEvent,
  });

  final VoidCallback onBack;
  final ValueChanged<Service> onOpenService;
  final void Function(InventoryCategory category, InventoryItem item) onOpenItem;
  final ValueChanged<EventItem> onOpenEvent;

  @override
  State<HomeSearchScreen> createState() => _HomeSearchScreenState();
}

class _HomeSearchScreenState extends State<HomeSearchScreen> {
  static const _suggestions = [
    'Napkin',
    'Calculator',
    'Class Suspension',
    'Free Printing',
    'Ballpen',
    'Pocket WiFi',
  ];

  final _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<_SearchCatalog> _loadCatalog() async {
    final repo = context.read<CatalogRepository>();
    final (services, categories, events) = await (
      repo.services(),
      repo.inventoryCategories(),
      repo.events(),
    ).wait;
    return _SearchCatalog(services: services, categories: categories, events: events);
  }

  void _applySuggestion(String text) {
    _queryController.text = text;
    _queryController.selection = TextSelection.collapsed(offset: text.length);
    setState(() => _query = text);
  }

  List<_MatchedItem> _matchItems(List<InventoryCategory> categories, String q) {
    final matches = <_MatchedItem>[];
    for (final category in categories) {
      final all = <InventoryItem>[
        ...?category.items,
        ...?category.materials,
        ...?category.slots,
      ];
      for (final item in all) {
        final haystack = '${item.name} ${category.name} ${item.info}'.toLowerCase();
        if (haystack.contains(q)) {
          matches.add(_MatchedItem(category: category, item: item));
        }
      }
    }
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final trimmed = _query.trim().toLowerCase();

    return Screen(
      scroll: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text(
                  'Search',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
            child: SearchField(
              controller: _queryController,
              hintText: 'Search items, services, or events...',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<_SearchCatalog>(
              load: _loadCatalog,
              builder: (context, catalog) {
                if (trimmed.isEmpty) {
                  return _buildSuggestions(colors);
                }

                final services = catalog.services
                    .where((s) => '${s.name} ${s.desc}'.toLowerCase().contains(trimmed))
                    .toList();
                final items = _matchItems(catalog.categories, trimmed);
                final events = catalog.events
                    .where((e) => '${e.name} ${e.badge} ${e.desc} ${e.date}'.toLowerCase().contains(trimmed))
                    .toList();

                if (services.isEmpty && items.isEmpty && events.isEmpty) {
                  return const EmptyState(
                    title: 'No results found',
                    subtitle: 'Try searching for a supply, service, or announcement.',
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.isNotEmpty) ...[
                      _SectionLabel('Items', count: items.length),
                      AppCard(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Column(
                          children: [
                            for (final (i, match) in items.indexed)
                              _SearchRow(
                                title: match.item.name,
                                subtitle: match.category.name,
                                trailing: StatusPill(data: match.item.status),
                                isLast: i == items.length - 1,
                                onTap: () => widget.onOpenItem(match.category, match.item),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                    ],
                    if (services.isNotEmpty) ...[
                      _SectionLabel('Services', count: services.length),
                      AppCard(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Column(
                          children: [
                            for (final (i, service) in services.indexed)
                              _SearchRow(
                                title: service.name,
                                subtitle: service.desc,
                                isLast: i == services.length - 1,
                                onTap: () => widget.onOpenService(service),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                    ],
                    if (events.isNotEmpty) ...[
                      _SectionLabel('Events & Announcements', count: events.length),
                      AppCard(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Column(
                          children: [
                            for (final (i, event) in events.indexed)
                              _SearchRow(
                                title: event.name,
                                subtitle: '${event.badge} · ${event.date}',
                                isLast: i == events.length - 1,
                                onTap: () => widget.onOpenEvent(event),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRY SEARCHING FOR',
          style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
              .copyWith(letterSpacing: AppLetterSpacing.wider),
        ),
        SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final label in _suggestions)
              GestureDetector(
                onTap: () => _applySuggestion(label),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    label,
                    style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textSecondary),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title, {required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        '${title.toUpperCase()} ($count)',
        style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
            .copyWith(letterSpacing: AppLetterSpacing.wider),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.title,
    required this.subtitle,
    required this.isLast,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool isLast;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: isLast ? null : BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            const SizedBox(width: 6),
            ChevronRightIcon(color: colors.textTertiary, size: 12),
          ],
        ),
      ),
    );
  }
}
