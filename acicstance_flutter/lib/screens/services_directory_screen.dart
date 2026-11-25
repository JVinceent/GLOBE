import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../router/open_service.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';

/// Phase 8 — Services Directory.
///
/// Redesigned to a 2-column image-card grid (photo on top, name +
/// description below), matching the reference "What's Hot" rewards grid
/// layout, instead of the old single-column icon+text list. Falls back to
/// each service's own gradient wash when a service has no photo yet, or if
/// its imageAsset fails to load (e.g. the file hasn't been added to
/// `assets/services/` yet), so a missing image degrades gracefully.
///
/// Still resolves through the same [openService] helper every other entry
/// point uses — a service opened from here reaches the exact same
/// destination as anywhere else.
class ServicesDirectoryScreen extends StatelessWidget {
  const ServicesDirectoryScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final toastStore = context.read<ToastStore>();

    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text(
                  'All Services',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<Service>>(
              load: context.read<CatalogRepository>().services,
              builder: (context, services) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, i) {
                final service = services[i];
                return _ServiceGridCard(
                  service: service,
                  onPressed: () => openService(context, service, toastStore),
                );
              },
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceGridCard extends StatefulWidget {
  const _ServiceGridCard({required this.service, required this.onPressed});

  final Service service;
  final VoidCallback onPressed;

  @override
  State<_ServiceGridCard> createState() => _ServiceGridCardState();
}

class _ServiceGridCardState extends State<_ServiceGridCard> {
  double _scale = 1;
  bool _imageFailed = false;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final service = widget.service;
    final isDark = colors.mode == ThemeMode2.dark;
    final grad = isDark ? service.gradDark : service.gradLight;
    final showImage = service.hasPhoto && service.imageAsset != null && !_imageFailed;

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.3,
                child: showImage
                    ? Image.asset(
                        service.imageAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) setState(() => _imageFailed = true);
                          });
                          return _GradientFallback(grad: grad);
                        },
                      )
                    : _GradientFallback(grad: grad),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        service.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          service.desc,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary)
                              .copyWith(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({required this.grad});

  final (int, int) grad;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(grad.$1), Color(grad.$2)],
        ),
      ),
    );
  }
}