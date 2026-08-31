import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.profile-id` (~line 1200 of INDEX.HTML) — the centered
/// avatar/name/sub block at the top of Profile, via acicstance-app's
/// `app/screens/profile/ProfileHeader.tsx`. `updateProfileView()` (~line
/// 2068) computes all three props from `currentUser`; this widget just
/// renders them.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.name, required this.sub, required this.initial});

  /// First-name greeting, e.g. "Hello, Michael" / "Hello, Guest".
  final String name;

  /// "SR-24-01059 · BSIT" for a signed-in student, or the guest prompt.
  final String sub;

  /// Single uppercase initial shown in the avatar circle.
  final String initial;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: 8, bottom: AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            margin: const EdgeInsets.only(bottom: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.colors.blueLight, theme.colors.blueDeep],
              ),
              boxShadow: theme.shadows.brandGlow,
            ),
            child: Text(
              initial,
              style: AppFont.poppinsExtraBold(fontSize: AppFontSize.display, color: Colors.white),
            ),
          ),
          Text(
            name,
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: theme.colors.textPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            style: AppFont.interRegular(fontSize: AppFontSize.base, color: theme.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
