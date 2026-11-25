import '../../models/app_config.dart';

/// Server-side app settings (`app_config`). Readable signed out — the update
/// check runs before login (BACKEND.md §7.4).
abstract interface class ConfigRepository {
  Future<AppConfig> appConfig();
}
