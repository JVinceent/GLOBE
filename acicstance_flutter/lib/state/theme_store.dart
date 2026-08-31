import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/palette.dart';

/// Ported from acicstance-app's `app/state/themeStore.ts`. INDEX.HTML boots
/// with `<body class="light-mode">` — i.e. the prototype's default appearance
/// is LIGHT, toggled independently of the OS via Profile > Settings (see
/// `.darkModeToggle` in the source). Defaults to light to match.
///
/// Persisted via shared_preferences — this is a UI preference only (not
/// app/business state), matching the RN store's AsyncStorage persistence. The
/// source itself has no persistence at all (no localStorage), so this is a
/// deliberate, narrow exception scoped to theme mode only — do NOT persist
/// other state (see AuthStore) without an equally explicit reason.
class ThemeStore extends ChangeNotifier {
  static const _prefsKey = 'acicstance/theme';

  ThemeMode2 _mode = ThemeMode2.light;
  ThemeMode2 get mode => _mode;

  /// Call once at app startup before first frame, or accept the light-mode
  /// default and let this resolve async (Phase 0: synchronous default is
  /// fine since no screens read persisted mode yet).
  Future<void> hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    if (stored == 'dark') {
      _mode = ThemeMode2.dark;
      notifyListeners();
    }
  }

  Future<void> setMode(ThemeMode2 mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, mode == ThemeMode2.dark ? 'dark' : 'light');
  }

  Future<void> toggle() => setMode(_mode == ThemeMode2.dark ? ThemeMode2.light : ThemeMode2.dark);
}
