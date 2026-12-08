import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../content/referral_links.dart';
import '../data/repositories/referrals_repository.dart';
import '../models/print_request.dart';
import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/tab_header.dart';
import 'referrals/referral_activity.dart';

class ReferralsScreen extends StatelessWidget {
  const ReferralsScreen({
    super.key,
    required this.webBase,
    required this.onBack,
    required this.onSignIn,
    required this.onTapNotifications,
  });

  final Uri? webBase;
  final VoidCallback onBack;
  final VoidCallback onSignIn;
  final VoidCallback onTapNotifications;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().currentUser;
    final signedIn = user != null && !user.guest;
    final code = signedIn ? user.referralCode?.trim() : null;
    final colors = AppTheme.of(context).colors;

    return Screen(
      background: ColoredBox(color: Color.alphaBlend(colors.blueLight.withValues(alpha: 0.03), colors.bg)),
      // Scrolls here rather than via `Screen(scroll: true)`, which would leave the
      // background only as tall as the content.
      child: SizedBox.expand(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xxl),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Row(
                    children: [
                      AppBackButton(onPressed: onBack),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Referrals',
                          style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary),
                        ),
                      ),
                      NotificationBell(onPressed: onTapNotifications),
                    ],
                  ),
                  const _InvitationBanner(),
                  if (!signedIn)
                    AppCard(
                      radius: AppCardRadius.lg,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.md,
                        children: [
                          _ReferralText('Sign in to view your referral link, code, and activity.'),
                          AppButton(label: 'Sign in', onPressed: onSignIn),
                        ],
                      ),
                    )
                  else if (code == null || code.isEmpty)
                    const AppCard(
                      radius: AppCardRadius.lg,
                      child: _ReferralText('Your account has no referral code yet.'),
                    )
                  else ...[
                    _ReferralLinkCard(link: webBase == null ? null : referralInviteLink(webBase!, code)),
                    _ReferralCodeCard(code: code),
                    LoadBuilder<ReferralOverview>(
                      key: ValueKey((user.id, code)),
                      load: context.read<ReferralsRepository>().overview,
                      builder: (context, overview) => ReferralActivity(overview: overview),
                      errorBuilder: (context, error, onRetry) => _ActivityUnavailable(error: error, onRetry: onRetry),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InvitationBanner extends StatelessWidget {
  const _InvitationBanner();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final dark = colors.mode == ThemeMode2.dark;
    final heading = AppFont.poppinsExtraBold(
      fontSize: AppFontSize.xxl,
      color: colors.textPrimary,
    ).copyWith(height: 1.2);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(colors.blueLight.withValues(alpha: dark ? 0.12 : 0.10), colors.surface),
            Color.alphaBlend(colors.blueLight.withValues(alpha: dark ? 0.24 : 0.24), colors.surface),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(flex: 2, child: Image.asset('assets/mascot/helphie-waving.png', excludeFromSemantics: true)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text('Invite classmates,', style: heading),
                  Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('earn', style: heading),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Brand.blueDeep,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                          child: Text('50 pts', style: heading.copyWith(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                  // Nothing writes `referral` ledger rows until BACKEND.md B6,
                  // so the copy must not promise a payout yet.
                  const _ReferralText(
                    'Share your referral link with classmates. Referral points aren’t being awarded yet.',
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

class _ReferralLinkCard extends StatelessWidget {
  const _ReferralLinkCard({required this.link});

  final Uri? link;

  Future<void> _copy(BuildContext context, Uri uri) async {
    try {
      await Clipboard.setData(ClipboardData(text: uri.toString()));
    } on Object {
      if (context.mounted) {
        await showAppMessage(context, title: 'Couldn’t copy link', description: 'Select the link to copy it manually.');
      }
      return;
    }
    if (context.mounted) {
      await showAppMessage(
        context,
        title: 'Referral link copied',
        description: 'Paste it into a message to invite a classmate.',
        actionLabel: 'Done',
      );
    }
  }

  Future<void> _share(BuildContext context, Uri uri) async {
    final box = context.findRenderObject();
    final origin = box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      await SharePlus.instance.share(
        ShareParams(text: uri.toString(), subject: 'Join me on aCICStance Corner', sharePositionOrigin: origin),
      );
    } on Object {
      if (context.mounted) {
        await showAppMessage(
          context,
          title: 'Couldn’t open sharing',
          description: 'Copy the link to share it manually.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final uri = link;
    final buttonText = AppFont.poppinsSemiBold(fontSize: AppFontSize.base);

    return AppCard(
      radius: AppCardRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Icon(Icons.link, color: colors.blueLight),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  'Your referral link',
                  style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
                ),
              ),
            ],
          ),
          if (uri == null)
            const _ReferralText(
              'A public app URL is needed to share links. You can give classmates your referral code.',
            )
          else ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.blueLight.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    // The scheme is noise on screen; Share and Copy send the full URL.
                    child: Text(
                      uri.toString().replaceFirst(RegExp('^https?://'), ''),
                      style: AppFont.poppinsSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy referral link',
                    onPressed: () => _copy(context, uri),
                    icon: Icon(Icons.copy_outlined, size: 20, color: colors.blueLight),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Builder(
                    builder: (context) => FilledButton.icon(
                      onPressed: () => _share(context, uri),
                      icon: const Icon(Icons.ios_share, size: 18),
                      label: const Text('Share link', textAlign: TextAlign.center),
                      style: FilledButton.styleFrom(
                        backgroundColor: Brand.blueDeep,
                        foregroundColor: Colors.white,
                        textStyle: buttonText,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
                        minimumSize: const Size(0, 44),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copy(context, uri),
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Copy link', textAlign: TextAlign.center),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.blueLight,
                      side: BorderSide(color: colors.blueLight),
                      textStyle: buttonText,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
                      minimumSize: const Size(0, 44),
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm))),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReferralCodeCard extends StatelessWidget {
  const _ReferralCodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return AppCard(
      radius: AppCardRadius.lg,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(Icons.sell_outlined, color: colors.blueLight),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Referral code',
              style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.blueLight.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: SelectableText(
                  code,
                  textAlign: TextAlign.center,
                  style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A failed load, kept visibly apart from the "No referrals yet" empty state.
class _ActivityUnavailable extends StatelessWidget {
  const _ActivityUnavailable({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final offline = error is RequestException && (error as RequestException).failure == RequestFailure.network;
    return AppCard(
      radius: AppCardRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Icon(offline ? Icons.wifi_off : Icons.cloud_off_outlined, color: colors.textTertiary),
          Text(
            offline ? 'You’re offline' : 'Referral history is unavailable',
            textAlign: TextAlign.center,
            style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
          ),
          _ReferralText(
            offline
                ? 'Check your connection to see your referral history.'
                : 'We can’t load it right now. Your referral code still works.',
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _ReferralText extends StatelessWidget {
  const _ReferralText(this.text, {this.textAlign});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: AppFont.poppinsRegular(fontSize: AppFontSize.base, color: AppTheme.of(context).colors.textSecondary),
  );
}
