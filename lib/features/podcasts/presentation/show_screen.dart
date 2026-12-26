import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/podcast.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Show',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: showAsync.when(
        loading: () => const MetricsLoadingState(),
        error: (_, _) => const MetricsErrorState(message: 'Show not found.'),
        data: (show) {
          return ListView(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            children: [
              MetricsText(
                show.title,
                variant: MetricsTextVariant.headlineLarge,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(
                show.host,
                variant: MetricsTextVariant.titleMedium,
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsText(show.description),
              const SizedBox(height: MetricsSpacing.lg),
              MetricsButton(
                label: followed ? 'Following' : 'Follow show',
                variant: followed
                    ? MetricsButtonVariant.secondary
                    : MetricsButtonVariant.primary,
                onPressed: () async {
                  final ok = await ref
                      .read(followedShowsProvider.notifier)
                      .toggle(show.id);
                  if (!ok && context.mounted) {
                    unawaited(
                      context.push(
                        '/auth?reason=Sign in to follow shows and get new-episode alerts.',
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              const MetricsText(
                'Episodes',
                variant: MetricsTextVariant.headlineSmall,
              ),
              const SizedBox(height: MetricsSpacing.md),
              episodesAsync.when(
                loading: () => const MetricsLoadingState(),
                error: (_, _) => const MetricsText('Could not load episodes.'),
                data: (episodes) => Column(
                  children: [
                    for (final episode in episodes)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: MetricsText(episode.title),
                        subtitle: MetricsText(
                          '${relativeTime(episode.publishedAt)} · ${formatDuration(Duration(seconds: episode.durationSeconds))}',
                          tone: MetricsTextTone.secondary,
                        ),
                        trailing: const Icon(Icons.play_circle_outline),
                        onTap: () =>
                            context.push('/podcasts/episode/${episode.id}'),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
