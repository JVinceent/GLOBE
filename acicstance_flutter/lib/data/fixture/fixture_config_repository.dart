import '../../models/app_config.dart';
import '../repositories/config_repository.dart';

/// [ConfigRepository] that never asks for an update (offline/tests).
class FixtureConfigRepository implements ConfigRepository {
  const FixtureConfigRepository({this.config = const AppConfig(latestVersion: '0.0.0', minSupportedVersion: '0.0.0')});

  final AppConfig config;

  @override
  Future<AppConfig> appConfig() async => config;
}
