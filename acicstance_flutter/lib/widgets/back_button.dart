import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'icon_button.dart';

/// Ports `.fb-back` — the chevron-left circular button used at the top of
/// every drill-down screen (Feedback, Printing, Inventory, Category/Item
/// Detail, Services Directory, ...), via acicstance-app's
/// `app/components/BackButton.tsx`.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.semanticLabel = 'Back'});

  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AppIconButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      child: Icon(Icons.chevron_left, size: 24, color: colors.textPrimary),
    );
  }
}
