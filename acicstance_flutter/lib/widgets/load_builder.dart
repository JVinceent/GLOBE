import 'dart:async';

import 'package:flutter/material.dart';

import '../data/load.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';

/// Runs [load] once and builds from its result, with shared loading and
/// error (retry) states. The read-side counterpart of the repository layer:
/// screens that used to read fixtures synchronously wrap their data-driven
/// part in this.
///
/// [load] is called once in initState and again only on Retry — never on
/// rebuild — so passing an inline closure is fine.
class LoadBuilder<T> extends StatefulWidget {
  const LoadBuilder({
    super.key,
    required this.load,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.reloadOn,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T value) builder;

  /// Optional custom placeholder; defaults to [LoadingView].
  final Widget? loading;

  /// Optional custom error state; defaults to [ErrorView]. Use it when the
  /// failed state must keep some UI around (e.g. a back button).
  final Widget Function(BuildContext context, Object error, VoidCallback retry)? errorBuilder;

  /// Each event re-runs [load] quietly: the current content stays on screen
  /// (no spinner) and is swapped when the new data arrives. Used for
  /// realtime updates, e.g. `CatalogRepository.inventoryChanges()`.
  final Stream<void>? reloadOn;

  @override
  State<LoadBuilder<T>> createState() => _LoadBuilderState<T>();
}

class _LoadBuilderState<T> extends State<LoadBuilder<T>> {
  Load<T> _state = const Loading();
  int _generation = 0;
  StreamSubscription<void>? _reloadSub;

  @override
  void initState() {
    super.initState();
    _run();
    _reloadSub = widget.reloadOn?.listen((_) => _run(quiet: true));
  }

  @override
  void dispose() {
    _reloadSub?.cancel();
    super.dispose();
  }

  Future<void> _run({bool quiet = false}) async {
    final generation = ++_generation;
    final keepContent = quiet && _state is Loaded<T>;
    if (!keepContent && _state is! Loading<T>) setState(() => _state = const Loading());
    try {
      final value = await widget.load();
      if (!mounted || generation != _generation) return;
      setState(() => _state = Loaded(value));
    } catch (error, stackTrace) {
      // Always report, never swallow: a programming error (e.g. a missing
      // provider) must not hide behind the friendly retry screen. Tests fail
      // on reported errors unless they `takeException()`; in production this
      // feeds FlutterError.onError → logs / Sentry (BACKEND.md §7.5).
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'load_builder',
        context: ErrorDescription('while loading data for ${widget.runtimeType}'),
      ));
      if (!mounted || generation != _generation) return;
      // A failed background refresh keeps showing the last good data.
      if (keepContent) return;
      setState(() => _state = Failed(error, stackTrace));
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_state) {
      Loading() => widget.loading ?? const LoadingView(),
      Loaded(:final value) => widget.builder(context, value),
      Failed(:final error) =>
        widget.errorBuilder?.call(context, error, _run) ?? ErrorView(error: error, onRetry: _run),
    };
  }
}

/// Default loading placeholder.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Center(
        child: SizedBox.square(
          dimension: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.6,
            color: colors.blueLight,
          ),
        ),
      ),
    );
  }
}

/// Default error state with a retry button. Shows a generic message — the
/// raw [error] is for logs (Sentry, B1), not for students.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.message,
  });

  final Object error;
  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message ?? 'Couldn’t load this right now.',
            textAlign: TextAlign.center,
            style: AppFont.poppinsBold(
              fontSize: AppFontSize.md,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: AppFont.interRegular(
              fontSize: AppFontSize.base,
              color: colors.textTertiary,
            ),
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Try again',
            variant: AppButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
