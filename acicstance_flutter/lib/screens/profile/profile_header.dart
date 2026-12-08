import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.isGuest,
    this.srCode,
    this.section,
  });

  final String name;
  final bool isGuest;
  final String? srCode;
  final String? section;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final detailStyle = AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.blueLight.withValues(alpha: 0.07),
            colors.blueLight.withValues(alpha: 0.05),
            colors.blueLight.withValues(alpha: 0),
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
      child: CustomPaint(
        painter: _ProfileWaves(colors.blueLight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xl),
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Brand.blueDeep,
                  border: Border.all(color: colors.surface, width: 4),
                  boxShadow: [
                    BoxShadow(color: colors.blueLight.withValues(alpha: 0.16), blurRadius: 16, offset: const Offset(0, 3)),
                  ],
                ),
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.displayLg, color: Colors.white),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isGuest ? 'Hello, Guest' : name,
                textAlign: TextAlign.center,
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary).copyWith(height: 1.2),
              ),
              if (isGuest || srCode != null || section != null) const SizedBox(height: AppSpacing.xs),
              if (isGuest)
                Text('Log in to save your points and history', textAlign: TextAlign.center, style: detailStyle)
              else if (srCode != null || section != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (srCode != null)
                      Flexible(child: Text('SR Code: $srCode', textAlign: TextAlign.center, style: detailStyle)),
                    if (srCode != null && section != null)
                      Container(
                        height: 14,
                        width: 1,
                        color: colors.border,
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      ),
                    if (section != null)
                      Flexible(child: Text('Section: $section', textAlign: TextAlign.center, style: detailStyle)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileWaves extends CustomPainter {
  const _ProfileWaves(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.06), color.withValues(alpha: 0)],
        stops: const [0, 0.52, 0.88],
      ).createShader(Offset.zero & size);

    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(width * 0.24, height * 0.14, width * 0.38, height * 0.42, width * 0.59, height * 0.48)
        ..quadraticBezierTo(width * 0.82, height * 0.55, width, height * 0.76)
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(width, height * 0.05)
        ..cubicTo(width * 0.78, height * 0.18, width * 0.63, height * 0.41, width * 0.4, height * 0.46)
        ..quadraticBezierTo(width * 0.18, height * 0.52, 0, height * 0.78)
        ..lineTo(0, height)
        ..lineTo(width, height)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProfileWaves oldDelegate) => oldDelegate.color != color;
}
