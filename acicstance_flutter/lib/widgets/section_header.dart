import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.section-header` (+ its `.small` and `.view-more-link` variants),
/// via acicstance-app's `app/components/SectionHeader.tsx`.
enum SectionHeaderVariant { normal, small }

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.variant = SectionHeaderVariant.normal,
    this.actionLabel,
    this.onAction,
    this.onTint = false,
    this.padding,
  });

  final String title;

  /// small matches `.section-header.small` — uppercase eyebrow style used
  /// for Quick Access / Services / Check This Out. normal matches the
  /// larger Poppins section titles.
  final SectionHeaderVariant variant;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// True inside `.events-section` (Check This Out), which sits on a solid
  /// blue card and needs white text instead of the default themed colors.
  final bool onTint;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final titleColor = onTint ? Colors.white : colors.textPrimary;
    final actionColor = onTint ? Colors.white : colors.blueLight;

    final titleStyle = variant == SectionHeaderVariant.small
        ? AppFont.interBold(fontSize: AppFontSize.sm, color: onTint ? Colors.white : colors.textTertiary)
            .copyWith(letterSpacing: AppLetterSpacing.wider)
        : AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: titleColor);

    final horizontal = onTint ? AppSpacing.lg + 4 : AppSpacing.xxl;
    final top = onTint ? AppSpacing.xl : AppSpacing.xxl;

    return Padding(
      padding: padding ?? EdgeInsets.only(left: horizontal, right: horizontal, top: top, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              variant == SectionHeaderVariant.small ? title.toUpperCase() : title,
              style: titleStyle,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!, style: AppFont.interBold(fontSize: AppFontSize.sm, color: actionColor)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 15, color: actionColor),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
