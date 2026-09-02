import 'package:flutter/material.dart';
import '../models/service.dart';
import '../theme/app_theme.dart';

enum ServiceCardVariant { carousel, hero }

/// Ports `.service-card` (+ `.has-photo`, general-purpose — see
/// `INDEX.HTML:1897-1916`'s `services.forEach()`, which applies it to every
/// service that has an `image`, not just one), via acicstance-app's
/// `app/components/ServiceCard.tsx`. A `hasPhoto` service without a photo
/// falls back to the same per-service two-color gradient wash every other
/// card uses: a dark-family gradient by default, swapped for the light
/// family in light mode.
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

    // Ports `.service-card.has-photo .service-name/.service-desc/.service-open`
    // (INDEX.HTML:349-354) — theme-aware, not a fixed white-on-photo look:
    // "dark app theme -> dark scrim -> needs light text. light app theme ->
    // light scrim -> needs dark text." (INDEX.HTML:346-348's own comment),
    // each with a soft text-shadow of the *opposite* tone (name gets a
    // slightly stronger shadow than desc/open, matching the source) for
    // extra contrast insurance right where the scrim is still settling in.
    final Color textColor;
    final Color descColor;
    final Color openColor;
    final List<Shadow> nameShadow;
    final List<Shadow> smallShadow; // desc + "Tap to open"
    if (service.hasPhoto) {
      if (isDark) {
        textColor = Colors.white;
        descColor = const Color(0xE0FFFFFF);
        openColor = const Color(0xFF8ECBFF);
        nameShadow = const [Shadow(color: Color(0x73000000), offset: Offset(0, 2), blurRadius: 10)];
        smallShadow = const [Shadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 6)];
      } else {
        textColor = const Color(0xFF172033);
        descColor = const Color(0xFF3D4A5C);
        openColor = const Color(0xFF0F5F9C);
        nameShadow = const [Shadow(color: Color(0x99FFFFFF), offset: Offset(0, 1), blurRadius: 4)];
        smallShadow = nameShadow;
      }
    } else {
      textColor = colors.textPrimary;
      descColor = colors.textSecondary;
      openColor = colors.blueLight;
      nameShadow = const [];
      smallShadow = const [];
    }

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
            Text(
              service.name,
              style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: textColor).copyWith(shadows: nameShadow),
            ),
            const SizedBox(height: 6),
            Text(
              service.desc,
              style: AppFont.interRegular(fontSize: AppFontSize.base, color: descColor)
                  .copyWith(height: 1.45, shadows: smallShadow),
            ),
            // The hero doesn't get a "Tap to open" row — it's a static
            // header, not a nav card.
            if (!_isHero)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Tap to open',
                      style: AppFont.interBold(fontSize: AppFontSize.sm, color: openColor)
                          .copyWith(shadows: smallShadow),
                    ),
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

    final hasImage = service.hasPhoto && service.imageAsset != null;

    // Ports `.service-card.has-photo` (INDEX.HTML:334-342) — a photo
    // background (`background-position:center 28%`, i.e. cropped a bit
    // above dead-center so faces/subjects near the top of the frame stay in
    // view) with a 5-stop dark scrim on top so the white text at the bottom
    // of the card stays legible. The scrim's stops differ between dark and
    // light app themes (INDEX.HTML:340-344) — both quoted verbatim below.
    final scrimStops = isDark
        ? const [
            Color(0x1A050C1A), // rgba(5,12,26,.10) 0%
            Color(0x38050C1A), // rgba(5,12,26,.22) 38%
            Color(0x9E050C1A), // rgba(5,12,26,.62) 60%
            Color(0xED050C1A), // rgba(5,12,26,.93) 80%
            Color(0xFC050C1A), // rgba(5,12,26,.99) 100%
          ]
        : const [
            Color(0x14DBEAFE), // rgba(219,234,254,.08) 0%
            Color(0x33DBEAFE), // rgba(219,234,254,.20) 38%
            Color(0x94DBEAFE), // rgba(219,234,254,.58) 60%
            Color(0xE6DBEAFE), // rgba(219,234,254,.90) 80%
            Color(0xFCDBEAFE), // rgba(219,234,254,.99) 100%
          ];
    const scrimTops = [0.0, 0.38, 0.60, 0.80, 1.0];

    final minHeight = _isHero ? 230.0 : (service.hasPhoto ? 250.0 : 210.0);

    final card = Container(
      width: _isHero ? double.infinity : widget.width,
      // A plain gradient card sizes to its (min-height-constrained) content
      // via the Column below, but the photo path needs a definite height
      // for Stack(fit: StackFit.expand) to fill — minHeight alone doesn't
      // give the Stack anything to expand into, so it collapses to zero and
      // the image never paints. Use a fixed `height` only for that path;
      // the plain path keeps its original min-height-only sizing.
      height: hasImage ? minHeight : null,
      constraints: hasImage ? null : BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        gradient: hasImage
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(grad.$1), Color(grad.$2)],
              ),
      ),
      clipBehavior: hasImage ? Clip.antiAlias : Clip.none,
      child: hasImage
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(service.imageAsset!, fit: BoxFit.cover, alignment: const Alignment(0, -0.44)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: scrimStops,
                      stops: scrimTops,
                    ),
                  ),
                ),
                Padding(padding: padding, child: body),
              ],
            )
          : Padding(padding: padding, child: body),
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
