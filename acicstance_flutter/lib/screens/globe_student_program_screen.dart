import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/screen.dart';
import '../widgets/tab_header.dart';
import 'home/greeting_card.dart';

/// True while the Globe Student Program page is showing. The tab bar reads it
/// to clear its selected tab, since the page is reached from the center button
/// but lives inside the Home branch.
final ValueNotifier<bool> globeProgramOpen = ValueNotifier(false);

class _OpenFlag extends StatefulWidget {
  const _OpenFlag({required this.child});

  final Widget child;

  @override
  State<_OpenFlag> createState() => _OpenFlagState();
}

class _OpenFlagState extends State<_OpenFlag> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => globeProgramOpen.value = true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => globeProgramOpen.value = false,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Globe Student Program page, opened from the center button of the tab bar.
/// Everything here only points to Globe's official page: program details,
/// eligibility and applications are handled there, not in this app.
class GlobeStudentProgramScreen extends StatelessWidget {
  const GlobeStudentProgramScreen({super.key, this.onTapNotifications});

  final VoidCallback? onTapNotifications;

  static final Uri programUrl = Uri.parse(
    'https://www.globe.com.ph/student-program#events',
  );

  static const _ways = <(IconData, String, String)>[
    (
      Icons.groups_outlined,
      'Volunteer & Ambassadorship',
      'Create content and take part in CSR volunteer activities.',
    ),
    (
      Icons.work_outline,
      'Student Internships',
      '3–6 months in Marketing, Technology, or Business.',
    ),
    (
      Icons.school_outlined,
      'Student Grants',
      'Pitch a school or organization project for marketing, logistics, or funding support.',
    ),
  ];

  static Future<void> _open(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final shadows = AppTheme.of(context).shadows;
    final navy = colors.textPrimary;

    return _OpenFlag(
      child: Screen(
        scroll: true,
        top: true,
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabHeader(onTapNotifications: onTapNotifications),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Featured banner: same card as Home's greeting card, with Helphie.
                  const GreetingCard(
                    margin: EdgeInsets.zero,
                    eyebrow: 'Globe Student Program',
                    headline: 'Make your next\nmove count.',
                    body: 'Learn, connect, and make an impact with Globe.',
                    mascotAsset: 'assets/mascot/helphie-walking.png',
                    mascotLabel: 'Helphie mascot',
                    mascotRightInset: 24,
                    eyebrowAsChip: true,
                    mascotDownShift: 10,
                    showMascotShadow: false,
                  ),
                  const SizedBox(height: 14),
                  // Events & Experiences
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      boxShadow: shadows.card,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Events & Experiences',
                                style: AppFont.poppinsExtraBold(
                                  fontSize: AppFontSize.lg,
                                  color: navy,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Join student-focused events, cinema block screenings, and special experiences.',
                                style: AppFont.interRegular(
                                  fontSize: AppFontSize.sm,
                                  color: colors.textSecondary,
                                ).copyWith(height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        'More ways to get involved',
                        style: AppFont.poppinsExtraBold(
                          fontSize: AppFontSize.lg,
                          color: navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final (icon, name, desc) in _ways)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        boxShadow: shadows.card,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: colors.blueLight.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              size: 24,
                              color: colors.blueLight,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: AppFont.interBold(
                                    fontSize: AppFontSize.md,
                                    color: navy,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  style: AppFont.interRegular(
                                    fontSize: AppFontSize.sm,
                                    color: colors.textSecondary,
                                  ).copyWith(height: 1.35),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _open(programUrl),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        gradient: LinearGradient(
                          colors: [colors.blueDeep, colors.blueMid],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Visit Globe Student Program',
                            style: AppFont.interBold(
                              fontSize: AppFontSize.md,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Program details and applications are handled on Globe’s official website.',
                    textAlign: TextAlign.center,
                    style: AppFont.interRegular(
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
