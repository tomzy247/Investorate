import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/podcast.dart';
import 'widgets/metrics_podcast_artwork.dart';
import 'widgets/metrics_podcast_show_episode_row.dart';
import 'widgets/metrics_podcasts_hero.dart';

final showProvider = FutureProvider.family<PodcastShow, String>((ref, id) {
  return ref.watch(podcastRepositoryProvider).fetchShow(id);
});

final showEpisodesProvider =
    FutureProvider.family<List<PodcastEpisode>, String>((ref, id) {
  return ref.watch(podcastRepositoryProvider).fetchEpisodes(showId: id);
});

class ShowScreen extends ConsumerWidget {
  const ShowScreen({super.key, required this.showId});

  final String showId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showAsync = ref.watch(showProvider(showId));
    final episodesAsync = ref.watch(showEpisodesProvider(showId));
    final followed = ref.watch(followedShowsProvider).contains(showId);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: context.colors.bgCanvas,
      body: showAsync.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.podcasts,
            ),
        error: (_, _) => const MetricsErrorState(message: 'Show not found.'),
        data: (show) {
          final episodes = episodesAsync.asData?.value ?? [];
          final sorted = [...episodes]
            ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
          final episodeCount =
              show.episodeCount ?? episodes.length;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    SizedBox(
                      height: 320 + top,
                      child: ClipRect(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                          child: Container(
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(podcastsHeaderBackgroundAsset),
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        MetricsSpacing.lg,
                        top + MetricsSpacing.sm,
                        MetricsSpacing.lg,
                        MetricsSpacing.xl,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _CircleHeaderIcon(
                                icon: Icons.arrow_back_rounded,
                                onPressed: () => context.pop(),
                              ),
                              const Spacer(),
                              _CircleHeaderIcon(
                                icon: Icons.more_horiz_rounded,
                                onPressed: () {},
                              ),
                            ],
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          _ShowCoverArt(show: show),
                          const SizedBox(height: MetricsSpacing.lg),
                          MetricsText(
                            show.title,
                            variant: MetricsTextVariant.headlineMedium,
                            fontWeight: FontWeight.w800,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: MetricsSpacing.xs),
                          MetricsText(
                            '${show.publisher} · ${show.scheduleHeadline ?? show.scheduleLabel} · $episodeCount episodes',
                            variant: MetricsTextVariant.bodyMedium,
                            tone: MetricsTextTone.secondary,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: FilledButton.icon(
                                  onPressed: sorted.isEmpty
                                      ? null
                                      : () async {
                                          final ep = sorted.first;
                                          await ref
                                              .read(playerProvider.notifier)
                                              .playEpisode(ep, show);
                                          if (context.mounted) {
                                            context.push(
                                              '/podcasts/episode/${ep.id}',
                                            );
                                          }
                                        },
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const MetricsText(
                                    'Play latest',
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: context.colors.bgAccent,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: MetricsSpacing.md,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: MetricsRadius.fullAll,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: MetricsSpacing.sm),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final ok = await ref
                                        .read(followedShowsProvider.notifier)
                                        .toggle(show.id);
                                    if (!ok && context.mounted) {
                                      unawaited(
                                        context.push(
                                          '/auth?reason=Sign in to follow shows.',
                                        ),
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    followed
                                        ? Icons.check_rounded
                                        : Icons.add_rounded,
                                    size: 20,
                                  ),
                                  label: MetricsText(
                                    followed ? 'Following' : 'Follow',
                                    fontWeight: FontWeight.w700,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: MetricsSpacing.md,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: MetricsRadius.fullAll,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: MetricsSpacing.sm),
                              _CircleHeaderIcon(
                                icon: Icons.notifications_none_rounded,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: MetricsText(
                                        'New episode alerts enabled.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          MetricsText(
                            show.description,
                            variant: MetricsTextVariant.bodyLarge,
                            tone: MetricsTextTone.secondary,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  color: context.colors.bgCanvas,
                  padding: const EdgeInsets.fromLTRB(
                    MetricsSpacing.lg,
                    MetricsSpacing.md,
                    MetricsSpacing.lg,
                    MetricsSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      const MetricsText(
                        'Episodes',
                        variant: MetricsTextVariant.headlineSmall,
                        fontWeight: FontWeight.w800,
                      ),
                      const Spacer(),
                      const MetricsText(
                        'Newest',
                        variant: MetricsTextVariant.labelLarge,
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF2563EB),
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
              episodesAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(MetricsSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (_, _) => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(MetricsSpacing.lg),
                    child: MetricsText('Could not load episodes.'),
                  ),
                ),
                data: (_) {
                  if (sorted.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(MetricsSpacing.lg),
                        child: MetricsText('No episodes yet.'),
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final episode = sorted[index];
                        return MetricsPodcastShowEpisodeRow(
                          episode: episode,
                          show: show,
                          onTap: () =>
                              context.push('/podcasts/episode/${episode.id}'),
                          onPlay: () async {
                            await ref
                                .read(playerProvider.notifier)
                                .playEpisode(episode, show);
                            if (context.mounted) {
                              context.push('/podcasts/episode/${episode.id}');
                            }
                          },
                        );
                      },
                      childCount: sorted.length,
                    ),
                  );
                },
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
}

class _CircleHeaderIcon extends StatelessWidget {
  const _CircleHeaderIcon({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}

class _ShowCoverArt extends StatelessWidget {
  const _ShowCoverArt({required this.show});

  final PodcastShow show;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        MetricsPodcastArtwork(
          variant: show.artworkVariant,
          size: 200,
          borderRadius: MetricsRadius.xxlAll,
          title: show.title,
          titleInside: true,
        ),
        if (show.id == 'morning-brief')
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MetricsText(
                  'NAIRAMETRICS',
                  variant: MetricsTextVariant.labelSmall,
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
      ],
    );
  }
}