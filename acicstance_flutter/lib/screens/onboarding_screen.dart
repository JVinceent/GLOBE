import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../content/onboarding.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/screen.dart';

/// Phase 3 — Onboarding.
///
/// Ports INDEX.HTML's `#onboardingView` (~line 1031): three slides
/// with a dot indicator and Next/Skip actions, via acicstance-app's
/// `app/screens/Onboarding.tsx`.
/// Slides are shown one at a time (not a swipeable carousel — the source has
/// no touch/swipe handling, only tap-driven Next/Skip, preserved as-is
/// here).
///
/// What's implemented here is the source's PER-SLIDE entrance tween
/// (`goToObStep()`'s fade+translateY, 400ms power2.out), which also fires
/// for the first slide on mount (the source calls `goToObStep(0)` as part of
/// `enterOnboarding()`).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  /// Called once the last slide's "Get Started" (or any slide's "Skip for
  /// now") is tapped — the caller navigates to Home.
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _translateY;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _buildSlideAnimation();
    _playEntrance();
  }

  void _buildSlideAnimation() {
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _translateY = Tween<double>(begin: 14, end: 0).animate(_opacity);
  }

  void _playEntrance() {
    final reducedMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (reducedMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Ports `enterHome()` — an immediate, un-delayed transition (unlike
  // Auth's post-toast 900ms delay, there's no toast here to wait out).
  void _goToHome() => widget.onDone();

  void _handleNext() {
    if (_step == onboardingSlides.length - 1) {
      _goToHome();
      return;
    }
    setState(() => _step = (_step + 1).clamp(0, onboardingSlides.length - 1));
    _playEntrance();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final slide = onboardingSlides[_step];
    final isLast = _step == onboardingSlides.length - 1;

    final indicators = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < onboardingSlides.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 7,
            width: i == _step ? 20 : 7,
            decoration: BoxDecoration(
              color: i == _step ? colors.blueLight : colors.border,
              borderRadius: BorderRadius.circular(i == _step ? 4 : 999),
            ),
          ),
        ],
      ],
    );
    final copy = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(offset: Offset(0, _translateY.value), child: child),
      ),
      child: Column(
        children: [
          _OnboardingHeading(slide: slide),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 270),
            child: Text(
              slide.desc,
              textAlign: TextAlign.center,
              style: AppFont.poppinsRegular(fontSize: 14, color: lightColors.textSecondary)
                  .copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
    final actions = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        children: [
          AppButton(
            label: isLast ? 'Get Started' : 'Next',
            labelStyle: AppFont.poppinsSemiBold(fontSize: 16, color: Colors.white),
            onPressed: _handleNext,
          ),
          AppButton(
            label: 'Skip for now',
            labelStyle: AppFont.poppinsMedium(fontSize: 13, color: colors.textTertiary),
            variant: AppButtonVariant.text,
            onPressed: _goToHome,
          ),
        ],
      ),
    );

    return Screen(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, viewport) {
          final topInset = MediaQuery.paddingOf(context).top;
          // Use the full width on phones and center the portrait artwork on wide windows.
          final width = viewport.maxWidth <= 480
              ? viewport.maxWidth
              : (viewport.maxHeight * 688 / 1536).clamp(320.0, 480.0).toDouble();
          // The quiet area beneath the illustrations starts around row 850 in all three images.
          final copyTop = math.max(width * 850 / 688 + 12, topInset + 48);

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: SingleChildScrollView(
                key: ValueKey(slide.id),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(
                        color: Brand.onboardingBackdrop,
                        child: Image.asset(
                          slide.backgroundAsset,
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: viewport.maxHeight),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(24, copyTop, 24, 26),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [copy, actions],
                          ),
                        ),
                      ),
                    ),
                    Positioned(top: topInset + 22, left: 0, right: 0, child: indicators),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OnboardingHeading extends StatelessWidget {
  const _OnboardingHeading({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final (headlineSize, highlightSize) = switch (slide.id) {
      'services' => (28.0, 31.0),
      'queue' => (38.0, 40.0),
      _ => (33.0, 33.0),
    };
    final headline = Text(
      slide.headline,
      textAlign: TextAlign.center,
      style: AppFont.poppinsExtraBold(
        fontSize: headlineSize,
        color: Brand.onboardingNavy,
      ).copyWith(height: 1.1),
    );
    const highlightGradient = LinearGradient(
      colors: [Brand.onboardingBlueStart, Brand.onboardingBlueEnd],
    );
    final highlight = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: highlightGradient.createShader,
      child: Text(
        slide.highlight,
        textAlign: TextAlign.center,
        style: AppFont.poppinsExtraBold(fontSize: highlightSize, color: Colors.white).copyWith(height: 1.1),
      ),
    );

    return Semantics(
      header: true,
      label: '${slide.headline} ${slide.highlight}',
      excludeSemantics: true,
      child: slide.id == 'points'
          ? Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              children: [headline, highlight],
            )
          : Column(mainAxisSize: MainAxisSize.min, children: [headline, highlight]),
    );
  }
}
