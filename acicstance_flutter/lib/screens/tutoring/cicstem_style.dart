/// The CICSTEM Upgrade event look, matched to the references in
/// `assets/CICSTEM-upgrade/`. A partner event keeps its own branding, so these
/// deliberately ignore the app theme: the screens look the same in light and
/// dark mode.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/screen.dart';

class CicstemColors {
  const CicstemColors._();

  static const ink = Color(0xFF282A39);
  static const sky = Color(0xFF44BDFA);
  static const subject = Color(0xFF1977C4);
  static const banner = Color(0xFF67D4F7);

  /// The solid "lip" under raised buttons and cards.
  static const lip = Color(0xFFA4E6F9);
}

class CicstemArt {
  const CicstemArt._();

  static const _dir = 'assets/cicstem';

  static const logo = '$_dir/logo.png';
  static const acicMark = '$_dir/acic_mark.png';
  static const landingBackground = '$_dir/bg_landing.png';
  static const skyBackground = '$_dir/bg_choose.png';
  static const helphieLanding = '$_dir/helphie_landing.png';
  static const helphieChoose = '$_dir/helphie_choose.png';
  static const helphieTutee = '$_dir/helphie_tutee.png';
  static const helphieTutor = '$_dir/helphie_tutor.png';
  static const penCup = '$_dir/pen_cup.png';
  static const book = '$_dir/book.png';
}

TextStyle cicstemText(double size, {Color color = Colors.white, FontWeight weight = FontWeight.w900}) =>
    GoogleFonts.nunito(fontSize: size, color: color, fontWeight: weight, height: 1.2);

/// Full-bleed event background with the content held to a phone-sized column,
/// so wide windows don't stretch the layout.
class CicstemScaffold extends StatelessWidget {
  const CicstemScaffold({
    super.key,
    required this.background,
    required this.child,
    this.safeBottom = true,
    this.domeTop,
  });

  final String background;
  final Widget child;

  /// False when artwork should run to the very bottom edge.
  final bool safeBottom;

  /// Only for [CicstemArt.landingBackground]: zooms it so the top of its white
  /// circle sits this far down the screen, for a mascot to stand on.
  final double? domeTop;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // White status icons on the blue artwork; the bottom edge is mid-blue on
      // the landing art and near-white on the sky art, so navigation icons differ.
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness:
            background == CicstemArt.landingBackground ? Brightness.light : Brightness.dark,
      ),
      child: Screen(
        bottom: safeBottom,
        background: domeTop == null
            ? Image.asset(background, fit: BoxFit.cover, alignment: Alignment.bottomCenter, excludeFromSemantics: true)
            : _DomeBackground(asset: background, domeTop: domeTop!),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}

class _DomeBackground extends StatelessWidget {
  const _DomeBackground({required this.asset, required this.domeTop});

  final String asset;
  final double domeTop;

  // Measured on the landing artwork: its size, and the row where the circle starts.
  static const _art = Size(297, 519);
  static const _artDomeTop = 310.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Big enough to reach the top of the screen and span its width.
        final scale = math.max(domeTop / _artDomeTop, constraints.maxWidth / _art.width);
        return Stack(
          children: [
            Positioned(
              top: domeTop - _artDomeTop * scale,
              left: (constraints.maxWidth - _art.width * scale) / 2,
              width: _art.width * scale,
              height: _art.height * scale,
              child: Image.asset(asset, fit: BoxFit.fill, excludeFromSemantics: true),
            ),
          ],
        );
      },
    );
  }
}

class CicstemBackButton extends StatelessWidget {
  const CicstemBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Back',
      padding: EdgeInsets.zero,
      icon: Container(
        width: 30,
        height: 30,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: const Icon(Icons.arrow_back_rounded, size: 20, color: CicstemColors.sky),
      ),
    );
  }
}

/// A white, tappable surface with the event's solid lip underneath.
class CicstemRaised extends StatelessWidget {
  const CicstemRaised({super.key, required this.child, this.onTap, this.radius = 18, this.lip = 5});

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final double lip;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [BoxShadow(color: CicstemColors.lip, offset: Offset(0, lip))],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? child : InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

/// The sky-blue JOIN / APPLY button.
class CicstemActionButton extends StatelessWidget {
  const CicstemActionButton({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    this.large = false,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      excludeSemantics: true,
      onTap: onPressed,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: CicstemColors.sky,
          foregroundColor: Colors.white,
          minimumSize: large ? const Size(108, 36) : const Size(92, 28),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label, style: cicstemText(large ? 16 : 14)),
      ),
    );
  }
}
