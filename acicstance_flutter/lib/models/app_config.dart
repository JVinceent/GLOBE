/// Server-side app settings (`app_config`, one row — BACKEND.md §3.2/§7.4).
class AppConfig {
  const AppConfig({
    required this.latestVersion,
    required this.minSupportedVersion,
    this.downloadUrl,
    this.maintenanceMessage,
  });

  /// Newest released version. Older installs see a dismissible prompt.
  final String latestVersion;

  /// Oldest version still allowed. Older installs are blocked until updated.
  final String minSupportedVersion;

  /// Where to get the new build (APK link during the pilot, Play Store later).
  final String? downloadUrl;

  /// Optional notice shown to everyone (e.g. planned downtime).
  final String? maintenanceMessage;
}

/// What the app should do about its version, given an [AppConfig].
enum UpdateStatus { upToDate, updateAvailable, updateRequired }

UpdateStatus updateStatusFor(String currentVersion, AppConfig config) {
  if (compareVersions(currentVersion, config.minSupportedVersion) < 0) return UpdateStatus.updateRequired;
  if (compareVersions(currentVersion, config.latestVersion) < 0) return UpdateStatus.updateAvailable;
  return UpdateStatus.upToDate;
}

/// Compares dotted versions numerically ("1.10.0" > "1.9.2"). Build suffixes
/// ("+14") and pre-release tags ("-beta") are ignored; missing parts count
/// as 0 ("1.2" == "1.2.0"). Returns <0, 0 or >0.
int compareVersions(String a, String b) {
  List<int> parts(String v) =>
      v.split(RegExp(r'[+-]')).first.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  final pa = parts(a);
  final pb = parts(b);
  for (var i = 0; i < (pa.length > pb.length ? pa.length : pb.length); i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}
