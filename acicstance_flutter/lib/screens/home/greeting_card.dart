import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';

/// Personalized greeting hero card at the top of Home.
/// Replaces the redundant points balance card (which already lives on the
/// Rewards tab) while keeping Home's brand-blue visual anchor.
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
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.blueDeep, colors.blueMid],
        ),
        boxShadow: theme.shadows.brandGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _timeGreeting(),
                style: AppFont.interBold(fontSize: AppFontSize.xs, color: const Color(0xCCFFFFFF))
                    .copyWith(letterSpacing: AppLetterSpacing.wider),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: const Color(0x47FFFFFF)),
                  ),
                  child: Text(
                    badge,
                    style: AppFont.interBold(fontSize: AppFontSize.xs, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _headline(),
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: Colors.white).copyWith(height: 1.2),
          ),
          const SizedBox(height: 4),
          Text(
            'What do you need from aCICStance Corner today?',
            style: AppFont.interRegular(fontSize: AppFontSize.base, color: const Color(0xD9FFFFFF))
                .copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}
