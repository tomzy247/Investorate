enum AppTabId { news, videos, podcasts, forum }

class AppTabConfig {
  const AppTabConfig({
    required this.id,
    required this.label,
    required this.enabled,
    required this.permanent,
  });

  final AppTabId id;
  final String label;
  final bool enabled;
  final bool permanent;
}

class AppRemoteConfig {
  const AppRemoteConfig({
    required this.tabs,
    required this.minSupportedVersion,
    required this.headlineMaxLength,
    required this.summaryMaxParagraphs,
    this.forumCharacterLimit = 280,
  });

  final List<AppTabConfig> tabs;
  final String minSupportedVersion;
  final int headlineMaxLength;
  final int summaryMaxParagraphs;
  final int forumCharacterLimit;

  bool get forumEnabled =>
      tabs.any((tab) => tab.id == AppTabId.forum && tab.enabled);

  List<AppTabConfig> get enabledTabs =>
      tabs.where((tab) => tab.enabled).toList(growable: false);

  /// Remote config may disable modules still shipped in the app; keep them visible.
  static List<AppTabConfig> mergeWithProductTabs(List<AppTabConfig> remote) {
    final remoteById = {for (final tab in remote) tab.id: tab};
    return phase3Fallback.tabs.map((fallback) {
      final fromApi = remoteById[fallback.id];
      final forceVisible = fallback.id == AppTabId.videos ||
          fallback.id == AppTabId.forum;
      if (fromApi == null) {
        return AppTabConfig(
          id: fallback.id,
          label: fallback.label,
          enabled: forceVisible || fallback.enabled,
          permanent: fallback.permanent,
        );
      }
      return AppTabConfig(
        id: fromApi.id,
        label: fromApi.label,
        enabled: forceVisible ? true : fromApi.enabled,
        permanent: fromApi.permanent,
      );
    }).toList(growable: false);
  }

  static const phase1Fallback = phase2Fallback;
  static const phase2Fallback = phase3Fallback;

  static const phase3Fallback = AppRemoteConfig(
    tabs: [
      AppTabConfig(
        id: AppTabId.news,
        label: 'News',
        enabled: true,
        permanent: true,
      ),
      AppTabConfig(
        id: AppTabId.videos,
        label: 'Videos',
        enabled: true,
        permanent: true,
      ),
      AppTabConfig(
        id: AppTabId.podcasts,
        label: 'Podcasts',
        enabled: true,
        permanent: true,
      ),
      AppTabConfig(
        id: AppTabId.forum,
        label: 'Forum',
        enabled: true,
        permanent: false,
      ),
    ],
    minSupportedVersion: '1.0.0',
    headlineMaxLength: 90,
    summaryMaxParagraphs: 2,
    forumCharacterLimit: 280,
  );
}
