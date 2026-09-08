import 'package:flutter/material.dart';
import '../../models/service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/service_card.dart';
import 'icons.dart';
 
/// Ports `#carousel` + `#dots` (~line 1107-1108) — one full-width service
/// card per "page", swipeable, with a pagination dot per service. The
/// active dot tracks the current page, same as the source's scroll
/// listener, via acicstance-app's `app/screens/home/ServicesCarousel.tsx`.
///
/// Uses `PageView.builder` + `PageController`, not a plain `ScrollController`
/// — `PageScrollPhysics` only computes a real snap-to-boundary target
/// against a `PageController`-backed scroll position (it queries
/// page/viewportFraction state a plain position doesn't have); paired with
/// a bare `ScrollController` it degrades to generic fling-based scrolling
/// with no reliable snap point, so cards could rest mid-drag instead of
/// snapping cleanly — this ports `.carousel{scroll-snap-type:x mandatory}`
/// (INDEX.HTML:283-291)'s native browser snap behavior faithfully.
class ServicesCarousel extends StatefulWidget {
  const ServicesCarousel({super.key, required this.services, required this.onOpen});
 
  final List<Service> services;
  final ValueChanged<int> onOpen;
 
  @override
  State<ServicesCarousel> createState() => _ServicesCarouselState();
}
 
class _ServicesCarouselState extends State<ServicesCarousel> {
  PageController? _controller;
  int _activeIndex = 0;
 
  // The carousel is inset by `AppSpacing.xxl` on each side (screen-edge
  // gutter, ports `.carousel{padding:2px 22px 4px}`) — a card fills the
  // remaining width, with `AppSpacing.lg` reserved as the gap to its
  // neighbor (ports `.carousel{gap:14px}`). `_cardStep` is one full
  // "page" — card + gap — which PageController's `viewportFraction` needs
  // expressed as a fraction of the PageView's own width (already inset by
  // the xxl padding below), not the full screen width.
  double get _screenWidth => MediaQuery.sizeOf(context).width;
  double get _viewportWidth => _screenWidth - AppSpacing.xxl * 2;
 
  /// Sliver of the next card left visible at the right edge by default, so
  /// it reads as "swipe for more" the moment Home loads — matches the
  /// reference's peeking second card.
  static const _peek = 48.0;
  double get _cardWidth => _viewportWidth - AppSpacing.lg - _peek;
  double get _viewportFraction => _viewportWidth > 0 ? (_cardWidth + AppSpacing.lg) / _viewportWidth : 1;
 
  // A large multiple of services.length so scrolling "backward" from the
  // start still lands on a valid (wrapped) page instead of hitting a hard
  // edge — this is what makes the loop feel infinite in both directions,
  // not just forward.
  int get _initialPage => widget.services.length * 5000;

  void _onPageChange() {
    final page = _controller?.page;
    if (page == null) return;
    final index = page.round() % widget.services.length;
    if (index != _activeIndex) setState(() => _activeIndex = index);
  }
 
  @override
  void dispose() {
    _controller?.removeListener(_onPageChange);
    _controller?.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    // viewportFraction depends on MediaQuery, which isn't available at
    // initState — build the controller once, lazily, on first build
    // (screen width/orientation don't change mid-session for this app).
    final controller = _controller ??= PageController(initialPage: _initialPage, viewportFraction: _viewportFraction)
      ..addListener(_onPageChange);
 
    return Column(
      children: [
        SizedBox(
          height: 320,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: PageView.builder(
              controller: controller,
              physics: const PageScrollPhysics(),
              padEnds: false,
              // No itemCount — an unbounded PageView paired with the huge
              // initialPage above and `% length` indexing below is what
              // makes this loop feel infinite in both directions instead
              // of stopping dead at the real first/last service.
              itemBuilder: (context, i) {
                final index = i % widget.services.length;
                final service = widget.services[index];
                return Padding(
                  padding: EdgeInsets.only(right: AppSpacing.lg),
                  child: ServiceCard(
                    service: service,
                    icon: serviceIcon(service.id),
                    width: _cardWidth,
                    height: 320,
                    onPressed: () => widget.onOpen(index),
                  ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl, bottom: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.services.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 6,
                  width: i == _activeIndex ? 16 : 6,
                  decoration: BoxDecoration(
                    color: i == _activeIndex ? colors.blueLight : colors.border,
                    borderRadius: BorderRadius.circular(i == _activeIndex ? 3 : 999),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}