import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.profile-row` — the icon+text(+chevron) list row reused by
/// Profile (Personal Information / Support / Settings sections) and (Phase
/// 8) the Services directory list, via acicstance-app's
/// `app/components/ProfileRow.tsx`.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onPressed,
    this.trailing,
    this.destructive = false,
    this.isLast = false,
    this.iconGradient,
    this.compact = false,
  });

  final Widget icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onPressed;

  /// Renders in place of the chevron — used for the Dark Mode / Push
  /// Notifications rows. Pass `const SizedBox.shrink()` to render neither
  /// (the source's #profileLogout row has no trailing chevron either).
  final Widget? trailing;

  /// Ports `.profile-row.logout` — red icon + label.
  final bool destructive;
  final bool isLast;
  final bool compact;

  /// Overrides the icon slot's flat surface2 background with a gradient —
  /// ports the Services Directory row's per-service gradient (Phase 8's
  /// shared-row-shape reuse).
  final (Color, Color)? iconGradient;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    final trailingWidget = trailing ??
        (onPressed != null
            ? Icon(Icons.chevron_right, size: 19, color: colors.textTertiary)
            : const SizedBox.shrink());

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: compact
              ? const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.lg)
              : const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xl),
          decoration: BoxDecoration(
            border: isLast ? null : Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.surface2,
                  borderRadius: BorderRadius.circular(10),
                  gradient: iconGradient != null
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [iconGradient!.$1, iconGradient!.$2],
                        )
                      : null,
                ),
                child: icon,
              ),
              SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppFont.interBold(fontSize: AppFontSize.md, color: destructive ? colors.error : colors.textPrimary),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              trailingWidget,
            ],
          ),
        ),
      ),
    );
  }
}
