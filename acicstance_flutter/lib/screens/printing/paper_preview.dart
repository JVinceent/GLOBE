import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.print-paper-preview` (~line 758 of INDEX.HTML) — the small
/// dog-eared card showing the selected paper size, sat beside the
/// paper-type tile grid (row height determined by its taller sibling via
/// stretch alignment, same as here), via acicstance-app's
/// `app/screens/printing/PaperPreview.tsx`. The source renders the size
/// label with `writing-mode:vertical-rl` + `rotate(180deg)`; Flutter has no
/// vertical writing mode, so this rotates a normal horizontal [Text] -90°
/// instead.
class PaperPreview extends StatelessWidget {
  const PaperPreview({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      width: 64,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(6),
        boxShadow: theme.shadows.card,
      ),
      child: Stack(
        children: [
          // The dog-ear fold, top-right corner.
          Positioned(
            top: 0,
            right: 0,
            child: CustomPaint(size: const Size(14, 14), painter: _DogEarPainter(colors.surface3)),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  label,
                  style: AppFont.interBold(fontSize: 9.5, color: colors.textTertiary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DogEarPainter extends CustomPainter {
  _DogEarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DogEarPainter oldDelegate) => oldDelegate.color != color;
}
