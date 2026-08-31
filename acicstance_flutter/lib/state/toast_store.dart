import 'package:flutter/foundation.dart';

/// Ported from acicstance-app's `app/state/toastStore.ts` — the source's
/// single global `showToast(msg, type)`. Every screen calls this instead of
/// managing its own toast UI. Kept intentionally dumb (no queue): the source
/// only ever shows one toast at a time too — a new call simply replaces
/// whatever is currently shown.
enum ToastType { normal, success, error }

class ToastState {
  const ToastState({required this.message, required this.type, required this.token});

  final String? message;
  final ToastType type;

  /// Increments on every show() so the Toast widget can retrigger its enter
  /// animation even if the same message is shown twice in a row.
  final int token;
}

class ToastStore extends ChangeNotifier {
  ToastState _state = const ToastState(message: null, type: ToastType.normal, token: 0);
  ToastState get state => _state;

  void show(String message, [ToastType type = ToastType.normal]) {
    _state = ToastState(message: message, type: type, token: _state.token + 1);
    notifyListeners();
  }
}
