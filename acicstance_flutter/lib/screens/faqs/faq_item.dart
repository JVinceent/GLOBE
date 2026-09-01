import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

/// Ports `.faq-item`/`.faq-q`/`.faq-a` (~line 373-379, wired up per-row in
/// `faqs.forEach`, ~line 3478-3494 of INDEX.HTML) — an independent
/// accordion row, via acicstance-app's `app/screens/faqs/FaqItem.tsx`: each
/// FAQ tracks its own open/closed state (the source never closes sibling
/// rows when one opens), the chevron rotates 90°, and the answer expands
/// via `AnimatedSize` — the same idiomatic-Flutter equivalent of RN's
/// measured-height Reanimated technique this migration already used for
/// `PrintSettingsCard` (Phase 11).
class FaqItem extends StatefulWidget {
  const FaqItem({super.key, required this.faq});

  final FaqEntry faq;

  @override
  State<FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<FaqItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: GestureDetector(
              onTap: () => setState(() => _open = !_open),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(widget.faq.q, style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                    ),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      turns: _open ? 0.25 : 0, // 90deg
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.chevron_right, size: 15, color: colors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      widget.faq.a,
                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.5),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
