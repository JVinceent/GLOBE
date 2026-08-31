import 'package:flutter/material.dart';
import '../data/fixtures/onboarding.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient.dart';
import '../widgets/app_button.dart';
import '../widgets/screen.dart';
import 'onboarding/slide_icons.dart';

/// Phase 3 — Onboarding.
///
/// Ports INDEX.HTML's `#onboardingView` (~line 1031): three slides
/// (queue/line, services-in-one-place, points/rewards), a dot indicator, and
/// Next/Skip actions, via acicstance-app's `app/screens/Onboarding.tsx`.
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
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final slide = onboardingSlides[_step];
    final isLast = _step == onboardingSlides.length - 1;

    return Screen(
      background: const Ambient(),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 26),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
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
              ),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => Opacity(
                    opacity: _opacity.value,
                    child: Transform.translate(offset: Offset(0, _translateY.value), child: child),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        margin: const EdgeInsets.only(bottom: 26),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(slide.grad.$1), Color(slide.grad.$2)],
                          ),
                          boxShadow: theme.shadows.brandGlow,
                        ),
                        child: slideIcon(slide.id),
                      ),
                      Text(
                        slide.headline,
                        textAlign: TextAlign.center,
                        style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl + 4, color: colors.textPrimary)
                            .copyWith(height: 1.2),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 270),
                        child: Text(
                          slide.desc,
                          textAlign: TextAlign.center,
                          style: AppFont.interRegular(fontSize: AppFontSize.lg, color: colors.textSecondary)
                              .copyWith(height: 1.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.lg),
              child: Column(
                children: [
                  AppButton(label: isLast ? 'Get Started' : 'Next', onPressed: _handleNext),
                  AppButton(label: 'Skip for now', variant: AppButtonVariant.text, onPressed: _goToHome),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
