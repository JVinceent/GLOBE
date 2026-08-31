import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.ss-empty-note` (dashed-border empty-cart placeholder) — the
/// source's one concrete empty state (School Supplies with nothing selected
/// yet), via acicstance-app's `app/components/EmptyState.tsx`. Reused for
/// any other "nothing here yet" list state (e.g. Transaction History,
/// Phase 5).
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return CustomPaint(
      painter: _DashedBorderPainter(color: colors.border, radius: AppRadii.md, strokeWidth: 1.5),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textSecondary),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Flutter has no native dashed-border style — this paints one directly,
/// matching CSS's `border-style: dashed`.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius, required this.strokeWidth});

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(strokeWidth / 2, strokeWidth / 2, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const gapWidth = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next.toDouble()), paint);
        distance += dashWidth + gapWidth;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.radius != radius || old.strokeWidth != strokeWidth;
}
