import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import 'load_builder.dart';
import 'service_card.dart';

/// The hero [ServiceCard] at the top of a service screen (Printing, School
/// Supplies, Hygiene, …), loaded by service id through [CatalogRepository].
///
/// [backButton] stays visible while loading and on failure — otherwise a
/// student could be stranded on a screen whose header didn't load.
class ServiceHero extends StatelessWidget {
  const ServiceHero({super.key, required this.serviceId, required this.icon, required this.backButton});

  final String serviceId;
  final Widget icon;
  final Widget backButton;

  /// ServiceCard's hero min-height, so loading doesn't shift the layout.
  static const _heroHeight = 230.0;

  @override
  Widget build(BuildContext context) {
    return LoadBuilder(
      load: () => context.read<CatalogRepository>().service(serviceId),
      loading: _placeholder(context, const SizedBox.shrink()),
      errorBuilder: (context, error, retry) =>
          _placeholder(context, ErrorView(error: error, onRetry: retry, message: 'Couldn’t load this service.')),
      builder: (context, service) => service == null
          ? _placeholder(context, const SizedBox.shrink())
          : ServiceCard(service: service, icon: icon, variant: ServiceCardVariant.hero, topOverlay: backButton),
    );
  }

  /// Same back-button position as [ServiceCard]'s own topOverlay.
  Widget _placeholder(BuildContext context, Widget body) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: _heroHeight + MediaQuery.paddingOf(context).top),
        child: Stack(
          children: [
            Padding(padding: EdgeInsets.only(top: _heroHeight / 3), child: Center(child: body)),
            Positioned(top: MediaQuery.paddingOf(context).top + 12, left: 16, child: backButton),
          ],
        ),
      );
}
