import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_podcast_data.dart';
import '../domain/podcast.dart';
import 'widgets/metrics_podcast_artwork.dart';
import 'widgets/metrics_podcasts_hero.dart';

class PodcastsHomeScreen extends ConsumerStatefulWidget {
  const PodcastsHomeScreen({super.key});

  @override
  ConsumerState<PodcastsHomeScreen> createState() => _PodcastsHomeScreenState();
}

class _PodcastsHomeScreenState extends ConsumerState<PodcastsHomeScreen> {
  PodcastCategory _category = PodcastCategory.all;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final showsAsync = ref.watch(showsProvider);
    final episodesAsync = ref.watch(podcastEpisodesProvider);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: showsAsync.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.podcasts,
            ),
        error: (_, _) => MetricsErrorState(
          message: 'Podcasts could not be loaded.',
          onRetry: () => ref.invalidate(showsProvider),
        ),
        data: (shows) {
          final useMock = ref.watch(mockContentEnabledProvider);
          final episodes = episodesAsync.maybeWhen(
            data: (value) => value,
            orElse: () => useMock ? mockEpisodes : const <PodcastEpisode>[],
          );
          final continueTarget = _resolveContinueListening(
            ref,
            shows,
            episodes,
            useMockFallback: useMock,
          );
          final filteredShows = _filterShows(shows);
          final filteredEpisodes = _filterEpisodes(episodes, shows);

          final listening = continueTarget;
          final showContinue = listening != null &&
              _episodeMatchesFilter(listening.episode, shows);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: MetricsPodcastsHero(
                  category: _category,
                  onCategorySelected: (value) =>
                      setState(() => _category = value),
                  continueEpisode: showContinue ? listening.episode : null,
                  continueShow: showContinue ? listening.show : null,
                  continuePosition:
                      showContinue ? listening.position : Duration.zero,
                  continueDuration:
                      showContinue ? listening.duration : Duration.zero,
                  onContinueOpen: showContinue
                      ? () => context.push(
                            '/podcasts/episode/${listening.episode.id}',
                          )
                      : null,
                  onContinuePlay: showContinue
                      ? () => _play(
                            ref,
                            listening.episode,
                            listening.show,
                          )
                      : null,
                  onSearch: () => context.push('/news/search'),
                  onProfile: () => context.push('/profile'),
                ),
              ),
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'Your shows',
                  topPadding: MetricsSpacing.xl,
                  onSeeAll: filteredShows.isNotEmpty
                      ? () => context.push(
                            '/podcasts/show/${filteredShows.first.id}',
                          )
                      : null,
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 192,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MetricsSpacing.lg,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredShows.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: MetricsSpacing.md),
                    itemBuilder: (context, index) {
                      final show = filteredShows[index];
                      return _YourShowTile(
                        show: show,
                        onTap: () =>
                            context.push('/podcasts/show/${show.id}'),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: MetricsSpacing.lg),
              ),
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'Latest episodes',
                  onSeeAll: () => context.push('/podcasts/show/market-close'),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final episode = filteredEpisodes[index];
                    final show = shows.firstWhere(
                      (item) => item.id == episode.showId,
                    );
                    return _LatestEpisodeRow(
                      episode: episode,
                      show: show,
                      onPlay: () => _play(ref, episode, show),
                      onTap: () =>
                          context.push('/podcasts/episode/${episode.id}'),
                    );
                  },
                  childCount: filteredEpisodes.length,
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: MetricsSpacing.xxxl),
              ),
            ],
          );
        },
      ),
    );
  }

  List<PodcastShow> _filterShows(List<PodcastShow> shows) {
    if (_category == PodcastCategory.all) {
      return shows.where((s) => s.id != 'ftm').take(3).toList();
    }
    return shows.where((s) => s.category == _category).toList();
  }

  List<PodcastEpisode> _filterEpisodes(
    List<PodcastEpisode> episodes,
    List<PodcastShow> shows,
  ) {
    final sorted = [...episodes]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return sorted
        .where((ep) => _episodeMatchesFilter(ep, shows))
        .take(8)
        .toList();
  }

  bool _episodeMatchesFilter(PodcastEpisode episode, List<PodcastShow> shows) {
    if (_category == PodcastCategory.all) return true;
    final show = shows.where((s) => s.id == episode.showId).firstOrNull;
    return show?.category == _category;
  }

  Future<void> _play(
    WidgetRef ref,
    PodcastEpisode episode,
    PodcastShow show,
  ) async {
    await ref.read(playerProvider.notifier).playEpisode(episode, show);
    if (mounted) {
      await context.push('/podcasts/episode/${episode.id}');
    }
  }
}

class _ContinueData {
  const _ContinueData({
    required this.episode,
    required this.show,
    required this.position,
    required this.duration,
  });

  final PodcastEpisode episode;
  final PodcastShow show;
  final Duration position;
  final Duration duration;
}

_ContinueData? _resolveContinueListening(
  WidgetRef ref,
  List<PodcastShow> shows,
  List<PodcastEpisode> episodes, {
  required bool useMockFallback,
}) {
  final player = ref.watch(playerProvider);
  final prefs = ref.read(prefsProvider);

  if (player.hasEpisode && player.position.inSeconds >= 30) {
    final episode = player.episode!;
    final show = player.show ??
        shows.firstWhere((item) => item.id == episode.showId);
    final duration = player.duration.inSeconds > 0
        ? player.duration
        : Duration(seconds: episode.durationSeconds);
    return _ContinueData(
      episode: episode,
      show: show,
      position: player.position,
      duration: duration,
    );
  }

  PodcastEpisode? bestEp;
  var bestPos = 0;
  for (final episode in episodes) {
    final pos = prefs.listenPosition(episode.id);
    if (pos > bestPos) {
      bestPos = pos;
      bestEp = episode;
    }
  }

  if (bestEp != null && bestPos > 0) {
    final show = showForId(bestEp.showId);
    return _ContinueData(
      episode: bestEp,
      show: show,
      position: Duration(seconds: bestPos),
      duration: Duration(seconds: bestEp.durationSeconds),
    );
  }

  if (!useMockFallback) return null;

  try {
    final demo = episodes.firstWhere(
      (e) => e.id == podcastContinueListenDemoEpisodeId,
    );
    return _ContinueData(
      episode: demo,
      show: showForId(demo.showId),
      position:
          const Duration(seconds: podcastContinueListenDemoPositionSeconds),
      duration: Duration(seconds: demo.durationSeconds),
    );
  } catch (_) {
    return null;
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.onSeeAll,
    this.topPadding = MetricsSpacing.none,
  });

  final String title;
  final VoidCallback? onSeeAll;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        topPadding,
        MetricsSpacing.lg,
        MetricsSpacing.md,
      ),
      child: Row(
        children: [
          MetricsText(
            title,
            variant: MetricsTextVariant.headlineSmall,
            fontWeight: FontWeight.w800,
          ),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: MetricsText(
                'See all',
                variant: MetricsTextVariant.labelLarge,
                color: colors.textLink,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _YourShowTile extends StatelessWidget {
  const _YourShowTile({required this.show, required this.onTap});

  final PodcastShow show;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.xxlAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MetricsPodcastArtwork(
              variant: show.artworkVariant,
              size: 140,
              borderRadius: MetricsRadius.xxlAll,
              title: show.title,
              titleInside: true,
            ),
            const SizedBox(height: MetricsSpacing.sm),
            MetricsText(
              show.title,
              variant: MetricsTextVariant.titleSmall,
              fontWeight: FontWeight.w800,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: MetricsSpacing.xs),
            MetricsText(
              show.scheduleLabel,
              variant: MetricsTextVariant.labelMedium,
              tone: MetricsTextTone.tertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestEpisodeRow extends StatelessWidget {
  const _LatestEpisodeRow({
    required this.episode,
    required this.show,
    required this.onPlay,
    required this.onTap,
  });

  final PodcastEpisode episode;
  final PodcastShow show;
  final VoidCallback onPlay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final minutes = episode.durationSeconds ~/ 60;

    return Material(
      color: colors.bgCanvas,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.md,
          ),
          child: Row(
            children: [
              MetricsPodcastArtwork(
                variant: show.artworkVariant,
                size: 56,
                borderRadius: MetricsRadius.mdAll,
              ),
              const SizedBox(width: MetricsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetricsText(
                      episode.title,
                      variant: MetricsTextVariant.titleMedium,
                      fontWeight: FontWeight.w700,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: MetricsSpacing.xs),
                    MetricsText(
                      '${show.title} · $minutes min · ${formatPodcastEpisodeDate(episode.publishedAt)}',
                      variant: MetricsTextVariant.labelMedium,
                      tone: MetricsTextTone.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MetricsSpacing.sm),
              Material(
                color: colors.bgHighlight.withValues(alpha: 0.35),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPlay,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: colors.bgBrand,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}