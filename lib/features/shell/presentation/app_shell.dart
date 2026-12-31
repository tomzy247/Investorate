import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/routing/metrics_route.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_icon.dart';
import '../../../core/widgets/metrics_text.dart';

import '../../podcasts/presentation/mini_player.dart';
import '../domain/app_config.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final raw = ref.watch(remoteConfigProvider).asData?.value ??
        AppRemoteConfig.phase3Fallback;
    final config = AppRemoteConfig(
      tabs: AppRemoteConfig.mergeWithProductTabs(raw.tabs),
      minSupportedVersion: raw.minSupportedVersion,
      headlineMaxLength: raw.headlineMaxLength,
      summaryMaxParagraphs: raw.summaryMaxParagraphs,
      forumCharacterLimit: raw.forumCharacterLimit,
    );
    final tabs = config.enabledTabs;
    final path = metricsCurrentPath(context);
    final hideMiniPlayer =
        path.contains('/episode/') || path.startsWith('/videos');
    final selectedIndex = tabs.indexWhere(
      (tab) => _branchFor(tab.id) == navigationShell.currentIndex,
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!hideMiniPlayer) const MiniPlayer(),
          _MetricsTabBar(
            tabs: tabs,
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            onSelected: (index) {
              final branch = _branchFor(tabs[index].id);
              navigationShell.goBranch(
                branch,
                initialLocation: branch == navigationShell.currentIndex,
              );
            },
          ),
        ],
      ),
    );
  }

  int _branchFor(AppTabId id) {
    return switch (id) {
      AppTabId.news => 0,
      AppTabId.videos => 1,
      AppTabId.podcasts => 2,
      AppTabId.forum => 3,
    };
  }
}

class _MetricsTabBar extends StatelessWidget {
  const _MetricsTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppTabConfig> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.bgSurface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              MetricsSpacing.sm,
              MetricsSpacing.sm,
              MetricsSpacing.sm,
              MetricsSpacing.xs,
            ),
            child: Row(
              children: [
                for (var index = 0; index < tabs.length; index++)
                  Expanded(
                    child: _MetricsTabItem(
                      label: tabs[index].label,
                      asset: _assetFor(tabs[index].id),
                      selected: index == selectedIndex,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _assetFor(AppTabId id) {
    return switch (id) {
      AppTabId.news => MetricsIcons.tabNews,
      AppTabId.videos => MetricsIcons.tabVideos,
      AppTabId.podcasts => MetricsIcons.tabPodcasts,
      AppTabId.forum => MetricsIcons.tabForum,
    };
  }
}

class _MetricsTabItem extends StatelessWidget {
  const _MetricsTabItem({
    required this.label,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color =
        selected ? MetricsPrimitives.blue500 : colors.iconSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MetricsSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MetricsIcon(asset: asset, color: color),
              const SizedBox(height: MetricsSpacing.xs),
              MetricsText(
                label,
                variant: MetricsTextVariant.labelMedium,
                color: selected
                    ? MetricsPrimitives.blue500
                    : colors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
