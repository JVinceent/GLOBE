import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<void> showAppMessage(
  BuildContext context, {
  required String title,
  required String description,
  String actionLabel = 'Dismiss',
}) async {
  await _showAppDialog(context, title: title, description: description, actionLabel: actionLabel, confirm: false);
}

Future<bool> confirmAppAction(
  BuildContext context, {
  required String title,
  required String description,
  required String actionLabel,
  String cancelLabel = 'Cancel',
}) {
  return _showAppDialog(
    context,
    title: title,
    description: description,
    actionLabel: actionLabel,
    cancelLabel: cancelLabel,
    confirm: true,
  );
}

Future<void> showUnavailableFeature(BuildContext context, String title) {
  return showAppMessage(context, title: title, description: 'This feature isn’t available in the app yet.');
}

Future<bool> _showAppDialog(
  BuildContext context, {
  required String title,
  required String description,
  required String actionLabel,
  String cancelLabel = 'Cancel',
  required bool confirm,
}) async {
  final route = RawDialogRoute<bool>(
    barrierDismissible: false,
    barrierColor: Colors.black45,
    traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
    transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) => SafeArea(
      child: AppDialog(
        title: title,
        description: description,
        actionLabel: actionLabel,
        cancelLabel: cancelLabel,
        confirm: confirm,
      ),
    ),
    transitionBuilder: (_, animation, _, child) {
      final progress = animation.drive(CurveTween(curve: Curves.easeOut));
      return FadeTransition(
        opacity: progress,
        child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(progress), child: child),
      );
    },
  );
  final accepted = await Navigator.of(context, rootNavigator: true).push(route);
  await route.completed;
  return accepted == true;
}

class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.cancelLabel,
    required this.confirm,
  });

  final String title;
  final String description;
  final String actionLabel;
  final String cancelLabel;
  final bool confirm;

  @override
  Widget build(BuildContext context) {
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20)));
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm)));
    final labelStyle = AppFont.poppinsSemiBold(fontSize: 14);
    final navigator = Navigator.of(context);

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: shape,
      constraints: const BoxConstraints(maxWidth: 400),
      insetPadding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              namesRoute: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppFont.poppinsBold(fontSize: 20, color: Brand.onboardingNavy),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppFont.poppinsRegular(fontSize: 14, color: lightColors.textSecondary).copyWith(height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (confirm) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Brand.blueDeep,
                        side: const BorderSide(color: Brand.blueDeep),
                        shape: buttonShape,
                        textStyle: labelStyle,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      ),
                      onPressed: () => navigator.pop(false),
                      child: Text(cancelLabel, textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Brand.blueDeep,
                      foregroundColor: Colors.white,
                      shape: buttonShape,
                      textStyle: labelStyle,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                    onPressed: () => navigator.pop(true),
                    child: Text(actionLabel, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
