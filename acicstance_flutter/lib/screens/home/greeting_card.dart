import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';

/// Personalized greeting hero card at the top of Home.
///
/// Styled after the CICS Alangilan Student Council visual identity: luminous
/// electric-blue silk folds, flowing fine contour lines, bold rounded white
/// "loopy" ribbons with a floating dot, and crisp white-pill accents.
class GreetingCard extends StatelessWidget {
  const GreetingCard({
    super.key,
    required this.user,
    this.now = DateTime.now,
  });

  final User? user;

  /// Injectable clock for deterministic greeting copy in tests and goldens.
  final DateTime Function() now;

  String _timeGreeting() {
    final hour = now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 18) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  String _headline() {
    final current = user;
    if (current == null || current.guest) return 'Welcome, Red Spartan!';
    final trimmed = current.name.trim();
    if (trimmed.isEmpty) return 'Welcome, Red Spartan!';
    final firstName = trimmed.split(RegExp(r'\s+')).first;
    return 'Hi, $firstName!';
  }

  String? _badgeLabel() {
    final current = user;
    if (current == null) return null;
    if (current.guest) return 'Guest';
    if (current.isOfficer) return 'Officer';
    final program = current.program?.trim();
    if (program != null && program.isNotEmpty) return program;
    return 'CICS';
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final badge = _badgeLabel();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.brandGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: CustomPaint(
          painter: _LoopyBannerPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      _timeGreeting(),
                      style: AppFont.interBold(fontSize: AppFontSize.xs, color: const Color(0xE6FFFFFF))
                          .copyWith(letterSpacing: AppLetterSpacing.wider),
                    ),
                    const Spacer(),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26003A8C),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          badge,
                          style: AppFont.interBold(fontSize: AppFontSize.xs, color: colors.blueDeep),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: Text(
                    _headline(),
                    style: AppFont.poppinsExtraBold(fontSize: 21, color: Colors.white).copyWith(
                      height: 1.18,
                      shadows: const [
                        Shadow(color: Color(0x2B003A8C), blurRadius: 8, offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 68),
                  child: Text(
                    'What do you need from aCICStance Corner today?',
                    style: AppFont.interMedium(fontSize: AppFontSize.base, color: const Color(0xEBFFFFFF))
                        .copyWith(height: 1.35),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24003A8C),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    'CICS Alangilan · Linked in Purpose',
                    style: AppFont.interBold(fontSize: 10, color: colors.blueDeep).copyWith(letterSpacing: 0.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the CICS Alangilan loopy-ribbon background: multi-stop electric blue
/// base, glossy diagonal light sweeps, fine organic contour waves, and thick
/// white rounded loop arcs with a floating dot and soft drop shadows.
class _LoopyBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;

    // 1. Rich multi-stop electric blue gradient base.
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0062E6),
          Color(0xFF0D8BFF),
          Color(0xFF2CB5FF),
        ],
        stops: [0.0, 0.56, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    // 2. Soft glossy diagonal silk sweep across the upper-right / center.
    final silkPath1 = Path()
      ..moveTo(w * 0.42, -h * 0.15)
      ..cubicTo(w * 0.62, h * 0.28, w * 0.78, h * 0.65, w * 1.08, h * 0.92)
      ..lineTo(w * 1.15, -h * 0.2)
      ..close();
    canvas.drawPath(
      silkPath1,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0x52FFFFFF),
            const Color(0x220052CC),
            const Color(0x000062E6),
          ],
        ).createShader(rect),
    );

    // Soft bright diagonal sheen along the left edge (echoing the white-blue fold).
    final silkPath2 = Path()
      ..moveTo(-w * 0.08, h * 0.25)
      ..cubicTo(w * 0.12, h * 0.52, w * 0.25, h * 0.85, w * 0.44, h * 1.15)
      ..lineTo(-w * 0.1, h * 1.15)
      ..close();
    canvas.drawPath(
      silkPath2,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0x47FFFFFF),
            const Color(0x14FFFFFF),
            const Color(0x00FFFFFF),
          ],
        ).createShader(rect),
    );

    // 3. Flowing fine translucent white contour waves.
    final fineStroke = Paint()
      ..color = const Color(0x42FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final contour1 = Path()
      ..moveTo(w * 0.52, -h * 0.08)
      ..cubicTo(w * 0.68, h * 0.18, w * 0.56, h * 0.52, w * 0.78, h * 0.68)
      ..cubicTo(w * 0.92, h * 0.78, w * 0.98, h * 0.52, w * 1.06, h * 0.32);
    canvas.drawPath(contour1, fineStroke);

    final contour2 = Path()
      ..moveTo(-w * 0.04, h * 0.68)
      ..cubicTo(w * 0.12, h * 0.56, w * 0.18, h * 0.86, w * 0.36, h * 0.96)
      ..cubicTo(w * 0.50, h * 1.04, w * 0.62, h * 0.88, w * 0.76, h * 1.08);
    canvas.drawPath(
      contour2,
      Paint()
        ..color = const Color(0x30FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );

    // 4. Signature bold white "loopy" ribbons + floating dot with soft shadows.
    void drawLoopyStroke(Path path, double strokeWidth) {
      // Soft ambient shadow beneath the glossy white ribbon.
      canvas.drawPath(
        path.shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x2B003285)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final ribbonWidth = (h * 0.13).clamp(14.0, 20.0);

    // Top-right sweeping white loop peeking from the upper-right edge.
    final topRightLoop = Path()
      ..moveTo(w * 0.88, -h * 0.18)
      ..cubicTo(w * 0.84, h * 0.16, w * 0.96, h * 0.32, w * 1.12, h * 0.24);
    drawLoopyStroke(topRightLoop, ribbonWidth);

    // Bottom-right bold white rounded bar curving into the lower-right corner.
    final bottomRightLoop = Path()
      ..moveTo(w * 0.79, h * 0.84)
      ..cubicTo(w * 0.86, h * 0.98, w * 0.97, h * 0.96, w * 1.06, h * 0.76);
    drawLoopyStroke(bottomRightLoop, ribbonWidth);

    // Iconic floating white dot beside the bottom-right ribbon tip.
    final dotCenter = Offset(w * 0.725, h * 0.74);
    final dotRadius = (h * 0.068).clamp(7.5, 10.5);
    canvas.drawCircle(
      dotCenter.translate(0, 3),
      dotRadius,
      Paint()
        ..color = const Color(0x2B003285)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(dotCenter, dotRadius, Paint()..color = Colors.white);

    // Subtle lower-left translucent loop echo for balanced flow.
    final bottomLeftEcho = Path()
      ..moveTo(-w * 0.06, h * 0.82)
      ..cubicTo(w * 0.03, h * 0.90, w * 0.07, h * 1.02, w * 0.05, h * 1.16);
    canvas.drawPath(
      bottomLeftEcho,
      Paint()
        ..color = const Color(0xD9FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ribbonWidth * 0.78
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
