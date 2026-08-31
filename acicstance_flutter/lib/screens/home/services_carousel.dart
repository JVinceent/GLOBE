import 'package:flutter/material.dart';
import '../../models/service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/service_card.dart';
import 'icons.dart';

/// Ports `#carousel` + `#dots` (~line 1107-1108) — one full-width service
/// card per "page", swipeable, with a pagination dot per service. The
/// active dot tracks the closest card to the current scroll offset, same as
/// the source's scroll listener, via acicstance-app's
/// `app/screens/home/ServicesCarousel.tsx`.
class ServicesCarousel extends StatefulWidget {
  const ServicesCarousel({super.key, required this.services, required this.onOpen});

  final List<Service> services;
  final ValueChanged<int> onOpen;

  @override
  State<ServicesCarousel> createState() => _ServicesCarouselState();
}

class _ServicesCarouselState extends State<ServicesCarousel> {
  final _controller = ScrollController();
  int _activeIndex = 0;

  double get _cardWidth => MediaQuery.sizeOf(context).width - AppSpacing.xxl * 2;
  double get _cardStep => _cardWidth + AppSpacing.lg;

  void _onScroll() {
    final index = (_controller.offset / _cardStep).round().clamp(0, widget.services.length - 1);
    if (index != _activeIndex) setState(() => _activeIndex = index);
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Column(
      children: [
        SizedBox(
          height: 250,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const PageScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            itemCount: widget.services.length,
            separatorBuilder: (context, index) => SizedBox(width: AppSpacing.lg),
            itemBuilder: (context, i) {
              final service = widget.services[i];
              return ServiceCard(
                service: service,
                icon: serviceIcon(service.id),
                width: _cardWidth,
                onPressed: () => widget.onOpen(i),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xxl - 8),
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
