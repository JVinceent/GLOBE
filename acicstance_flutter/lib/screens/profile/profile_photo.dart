import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local profile photo. Persisted per user on this device only (a file
/// in app storage + its path in shared_preferences); it is not uploaded, so it
/// is not visible to officers and doesn't survive a reinstall. Syncing it to
/// the backend is a future BACKEND.md phase. Every call fails soft: a missing
/// plugin or file just means "no photo".
class ProfilePhoto {
  const ProfilePhoto._();

  static String _prefKey(String userKey) => 'profile_photo_$userKey';

  static Future<Uint8List?> load(String userKey) async {
    if (kIsWeb) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_prefKey(userKey));
      if (path == null) return null;
      final file = File(path);
      return await file.exists() ? await file.readAsBytes() : null;
    } catch (_) {
      return null;
    }
  }

  /// Opens the system image picker. Returns the chosen (uncropped) bytes, or
  /// null if the user cancelled.
  static Future<Uint8List?> pick() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    return result?.files.singleOrNull?.bytes;
  }

  /// Saves the cropped photo (PNG) for [userKey], replacing any previous one.
  static Future<void> save(String userKey, Uint8List bytes) async {
    if (kIsWeb) return; // in-memory only on web
    try {
      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getString(_prefKey(userKey));
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/profile_${userKey}_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes);
      await prefs.setString(_prefKey(userKey), file.path);
      if (old != null) {
        final oldFile = File(old);
        if (await oldFile.exists()) await oldFile.delete();
      }
    } catch (_) {
      // Still shown for this session even if it couldn't be saved.
    }
  }

  static Future<void> remove(String userKey) async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final old = prefs.getString(_prefKey(userKey));
      await prefs.remove(_prefKey(userKey));
      if (old != null) {
        final file = File(old);
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}
  }
}
