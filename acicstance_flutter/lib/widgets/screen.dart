import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Root container for every screen, ported from acicstance-app's
/// `app/components/Screen.tsx`. INDEX.HTML wraps every view in a decorative
/// `.phone-frame` bezel — that's a marketing-mockup device chrome, not part
/// of the app itself, so it is intentionally NOT reproduced here: a real
/// device already provides its own frame. What IS ported is the frame's
/// content behavior: a themed background, safe-area insets, and (for
/// scrollable views) a hidden scrollbar with the same top/bottom breathing
/// room as `.home-content` etc.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.child,
    this.scroll = false,
    this.top = true,
    this.bottom = true,
    this.padding,
    this.background,
    this.controller,
  });

  final Widget child;

  /// False for screens that manage their own scrolling (e.g. a ListView).
  final bool scroll;
  final bool top;
  final bool bottom;
  final EdgeInsets? padding;

  /// Optional decorative layer painted behind [child], inside the themed
  /// background but behind the safe-area content — e.g. [Ambient] on
  /// Auth/Onboarding. Ignored for hit-testing by the caller's own widget
  /// (Ambient already wraps itself in IgnorePointer).
  final Widget? background;

  /// Optional [ScrollController] for [scroll] screens that need to read or
  /// drive the scroll offset themselves — e.g. Home's "Back to Top" action.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    final body = scroll
        ? SingleChildScrollView(
            controller: controller,
            padding: (padding ?? EdgeInsets.zero).add(const EdgeInsets.only(bottom: 20)),
            child: child,
          )
        : Padding(padding: padding ?? EdgeInsets.zero, child: child);

    // Scaffold (not a plain Container) — screens built on top of Screen use
    // Material widgets (TextField, InkWell, showModalBottomSheet, ...),
    // which require a Material ancestor; Scaffold also gives keyboard
    // avoidance for free, matching RN's KeyboardAvoidingView usage in Auth.
    return Scaffold(
      backgroundColor: colors.bg,
      body: Stack(
        children: [
          if (background != null) Positioned.fill(child: background!),
          SafeArea(top: top, bottom: bottom, child: body),
        ],
      ),
    );
  }
}
