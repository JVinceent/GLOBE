import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/officer_repository.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/load_builder.dart';
import '../../widgets/profile_row.dart';
import '../../widgets/section_header.dart';
import 'console_page.dart';

/// Stock (B5): update counts after a restock or a shelf count. The change
/// reaches every open Inventory / request screen live (realtime on
/// `inventory_items`). Requests already submitted keep their reserved units.
class OfficerStockScreen extends StatefulWidget {
  const OfficerStockScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerStockScreen> createState() => _OfficerStockScreenState();
}

class _OfficerStockScreenState extends State<OfficerStockScreen> {
  int _version = 0;

  Future<void> _edit(StockItem item) async {
    final available = TextEditingController(text: '${item.available}');
    final total = TextEditingController(text: item.total?.toString() ?? '');
    final saved = await showConsoleSheet<bool>(
      context,
      title: item.name,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NumberField(controller: available, label: 'Available now'),
          SizedBox(height: AppSpacing.md),
          _NumberField(controller: total, label: 'Total owned (leave empty if not counted)'),
          SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Save', onPressed: () => Navigator.of(sheet).pop(true)),
        ],
      ),
    );
    if (saved != true || !mounted) return;
    final a = int.tryParse(available.text.trim());
    final t = total.text.trim().isEmpty ? null : int.tryParse(total.text.trim());
    if (a == null || (total.text.trim().isNotEmpty && t == null)) return;
    final repo = context.read<OfficerRepository>();
    final ok = await runConsoleAction(
      context,
      () => repo.setStock(item.id, available: a, total: t),
      title: 'Update stock?',
      actionLabel: 'Update stock',
      description: 'Set available stock for ${item.name} to $a${t == null ? '' : ' out of $t'}.',
      successTitle: 'Stock updated',
      successDescription: '${item.name} now has $a available.',
    );
    if (ok && mounted) setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return ConsolePage(
      title: 'Stock',
      onBack: widget.onBack,
      child: LoadBuilder<List<StockItem>>(
        key: ValueKey(_version),
        load: context.read<OfficerRepository>().stockItems,
        builder: (context, items) {
          final byCategory = <String, List<StockItem>>{};
          for (final i in items) {
            byCategory.putIfAbsent(i.categoryName, () => []).add(i);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final MapEntry(key: category, value: list) in byCategory.entries) ...[
                SectionHeader(title: category, variant: SectionHeaderVariant.small),
                AppCard(
                  margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, item) in list.indexed)
                        ProfileRow(
                          icon: Icon(
                            Icons.inventory_2_outlined,
                            size: 20,
                            color: item.available == 0 ? colors.error : colors.blueLight,
                          ),
                          title: item.name,
                          subtitle: item.label,
                          onPressed: () => _edit(item),
                          isLast: i == list.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      );
}
