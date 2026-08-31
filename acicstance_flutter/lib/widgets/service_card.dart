import 'package:flutter/material.dart';
import '../models/service.dart';
import '../theme/app_theme.dart';

enum ServiceCardVariant { carousel, hero }

/// Ports `.service-card` (+ `.has-photo` for Free Printing's photo hero
/// card), via acicstance-app's `app/components/ServiceCard.tsx`. Same
/// per-service two-color wash technique as the source: a dark-family
/// gradient by default, swapped for the light family in light mode.
class ServiceCard extends StatefulWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.icon,
    this.onPressed,
    this.width = 300,
    this.variant = ServiceCardVariant.carousel,
    this.topOverlay,
  });

  final Service service;
  final Widget icon;
  final VoidCallback? onPressed;

  /// Fixed width for the Home carousel; omit (default) to fill the row
  /// (the All Services directory renders these as a list row instead — see
  /// widgets/profile_row.dart for that shape, Phase 8).
  final double width;

  /// hero ports `.print-hero` (Free Printing, Phase 11) — the exact same
  /// service-card.has-photo component with overrides layered on: static (no
  /// press feedback, this card isn't itself a nav target), full-bleed width
  /// instead of fixed carousel sizing, bottom-only 28px corners, and a
  /// topOverlay (the back button) floating over the image.
  final ServiceCardVariant variant;
  final Widget? topOverlay;

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  double _scale = 1;
  bool get _isHero => widget.variant == ServiceCardVariant.hero;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final service = widget.service;
    final isDark = colors.mode == ThemeMode2.dark;
    final grad = isDark ? service.gradDark : service.gradLight;
    final textColor = service.hasPhoto ? Colors.white : colors.textPrimary;
    final descColor = service.hasPhoto ? const Color(0xE0FFFFFF) : colors.textSecondary;
    final openColor = service.hasPhoto ? const Color(0xFF8ECBFF) : colors.blueLight;

    final body = Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: _isHero ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Container(
              width: 46,
              height: 46,
              margin: EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(service.iconGrad.$1), Color(service.iconGrad.$2)],
                ),
              ),
              alignment: Alignment.center,
              child: widget.icon,
            ),
            if (!_isHero) const Spacer(),
            Text(service.name, style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: textColor)),
            const SizedBox(height: 6),
            Text(
              service.desc,
              style: AppFont.interRegular(fontSize: AppFontSize.base, color: descColor).copyWith(height: 1.45),
            ),
            // The hero doesn't get a "Tap to open" row — it's a static
            // header, not a nav card.
            if (!_isHero)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Tap to open', style: AppFont.interBold(fontSize: AppFontSize.sm, color: openColor)),
                    const SizedBox(width: 5),
                    Icon(Icons.chevron_right, size: 17, color: openColor),
                  ],
                ),
              ),
          ],
        ),
      ],
    );

    final cardRadius = _isHero
        ? const BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28))
        : BorderRadius.circular(20);
    final safeTop = MediaQuery.paddingOf(context).top;
    final padding = _isHero
        ? EdgeInsets.only(top: safeTop + 56, bottom: AppSpacing.xl, left: AppSpacing.xl, right: AppSpacing.xl)
        : EdgeInsets.all(AppSpacing.xl);

    final card = Container(
      width: _isHero ? double.infinity : widget.width,
      constraints: BoxConstraints(minHeight: _isHero ? 230 : (service.hasPhoto ? 250 : 210)),
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(grad.$1), Color(grad.$2)],
        ),
      ),
      child: body,
    );

    final content = Container(
      decoration: BoxDecoration(borderRadius: cardRadius, boxShadow: theme.shadows.card),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          card,
          if (widget.topOverlay != null)
            Positioned(top: safeTop + 12, left: 16, child: widget.topOverlay!),
        ],
      ),
    );

    if (_isHero) {
      // `.print-hero:hover/:active{transform:none}` — static, no press
      // feedback; the card itself isn't a button.
      return content;
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.98),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(scale: _scale, duration: const Duration(milliseconds: 100), child: content),
    );
  }
}
