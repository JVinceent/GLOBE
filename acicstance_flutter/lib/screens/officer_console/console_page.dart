import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../widgets/app_dialog.dart';
import '../../theme/app_theme.dart';
import '../../widgets/back_button.dart';
import '../../widgets/screen.dart';

/// The frame every officer-console page shares: back button + title, then
/// the content. Laid out to work on the desk PC's web build too (D4).
class ConsolePage extends StatelessWidget {
  const ConsolePage({super.key, required this.title, required this.onBack, required this.child, this.action});

  final String title;
  final VoidCallback onBack;
  final Widget child;

  /// Optional header button (e.g. "Add slot").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    // Phones use the full width; on the desk PC / tablets the content stays a
    // readable column instead of stretching across the screen (D4, §11 Q6).
    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 26),
      child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: _body(colors)),
      ),
    );
  }

  Widget _body(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
          child: Row(
            children: [
              AppBackButton(onPressed: onBack, semanticLabel: 'Back'),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
              ?action,
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// A themed bottom sheet for console forms; resolves to what [builder]
/// pops with.
Future<T?> showConsoleSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder}) {
  final colors = AppTheme.of(context).colors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    // Scrolls, so a long form (Events) still fits with the keyboard up.
    builder: (sheetContext) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xl + MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
          ),
          SizedBox(height: AppSpacing.lg),
          builder(sheetContext),
        ],
      ),
    ),
  );
}

/// Confirms a console write and shows its result.
Future<bool> runConsoleAction(
  BuildContext context,
  Future<void> Function() action, {
  required String title,
  required String description,
  required String actionLabel,
  required String successTitle,
  required String successDescription,
}) async {
  if (!await confirmAppAction(
    context,
    title: title,
    description: description,
    actionLabel: actionLabel,
  ) || !context.mounted) {
    return false;
  }
  try {
    await action();
    if (context.mounted) {
      await showAppMessage(context, title: successTitle, description: successDescription, actionLabel: 'Done');
    }
    return true;
  } on RequestException catch (e) {
    if (e.failure == RequestFailure.unknown) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'officer console'));
    }
    if (context.mounted) await showAppMessage(context, title: 'Change not saved', description: e.message);
    return false;
  }
}

/// "Mon, Nov 10 · 2:30 PM"
String formatConsoleTime(DateTime t) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '${days[t.weekday - 1]}, ${months[t.month - 1]} ${t.day} · '
      '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}
