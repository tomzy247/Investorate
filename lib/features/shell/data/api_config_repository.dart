import '../../../core/network/nairametrics_api_client.dart';
import '../domain/app_config.dart';
import 'config_repository.dart';

class ApiConfigRepository implements ConfigRepository {
  ApiConfigRepository(this._client);

  final NairametricsApiClient _client;

  @override
  Future<AppRemoteConfig> fetch() async {
    try {
      final json = await _client.getJson('/api/v1/app-config');
      return _map(json);
    } catch (_) {
      return AppRemoteConfig.phase3Fallback;
    }
  }

  AppRemoteConfig _map(Map<String, dynamic> json) {
    final limits = json['limits'] as Map<String, dynamic>? ?? const {};
    final minVersion = json['minAppVersion'] as Map<String, dynamic>? ?? const {};
    final tabsRaw = json['tabs'];
    final tabs = <AppTabConfig>[];
    if (tabsRaw is List) {
      for (final tab in tabsRaw) {
        if (tab is! Map<String, dynamic>) continue;
        final id = tab['id'] as String? ?? '';
        final tabId = switch (id) {
          'news' => AppTabId.news,
          'videos' => AppTabId.videos,
          'podcasts' => AppTabId.podcasts,
          'forum' => AppTabId.forum,
          _ => null,
        };
        if (tabId == null) continue;
        tabs.add(
          AppTabConfig(
            id: tabId,
            label: tab['label'] as String? ?? id,
            enabled: tab['enabled'] as bool? ?? true,
            permanent: (tab['type'] as String?) == 'permanent',
          ),
        );
      }
    }

    final mergedTabs = AppRemoteConfig.mergeWithProductTabs(
      tabs.isEmpty ? AppRemoteConfig.phase3Fallback.tabs : tabs,
    );

    return AppRemoteConfig(
      tabs: mergedTabs,
      minSupportedVersion: minVersion['ios'] as String? ??
          minVersion['android'] as String? ??
          '1.0.0',
      headlineMaxLength:
          (limits['appHeadlineMaxChars'] as num?)?.toInt() ?? 90,
      summaryMaxParagraphs:
          (limits['summaryMaxParagraphs'] as num?)?.toInt() ?? 2,
    );
  }
}