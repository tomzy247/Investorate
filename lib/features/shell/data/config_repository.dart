import '../domain/app_config.dart';

abstract class ConfigRepository {
  Future<AppRemoteConfig> fetch();
}

class MockConfigRepository implements ConfigRepository {
  @override
  Future<AppRemoteConfig> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return AppRemoteConfig.phase3Fallback;
  }
}
