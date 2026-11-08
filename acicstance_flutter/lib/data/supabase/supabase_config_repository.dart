import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/app_config.dart';
import '../repositories/config_repository.dart';

/// [ConfigRepository] over the single-row `app_config` table.
class SupabaseConfigRepository implements ConfigRepository {
  const SupabaseConfigRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<AppConfig> appConfig() async {
    final row = await _client
        .from('app_config')
        .select('latest_version, min_supported_version, download_url, maintenance_message')
        .single();
    return AppConfig(
      latestVersion: row['latest_version'] as String,
      minSupportedVersion: row['min_supported_version'] as String,
      downloadUrl: row['download_url'] as String?,
      maintenanceMessage: row['maintenance_message'] as String?,
    );
  }
}
