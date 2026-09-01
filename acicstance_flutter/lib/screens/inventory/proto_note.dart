import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.inv-proto-note` (~line 432 of INDEX.HTML) — the italic prototype
/// disclaimer repeated at the end of Inventory root (Phase 9's own inline
/// copy of this same text), Category Detail, and Item Detail, via
/// acicstance-app's `app/screens/inventory/ProtoNote.tsx`.
class ProtoNote extends StatelessWidget {
  const ProtoNote({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Text(
      'Sample availability — updates in real time in the live system.',
      textAlign: TextAlign.center,
      style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary)
          .copyWith(fontStyle: FontStyle.italic),
    );
  }
}
