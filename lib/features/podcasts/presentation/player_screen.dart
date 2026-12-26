import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/podcast.dart';

final episodeProvider = FutureProvider.family<PodcastEpisode, String>((ref, id) {
  return ref.watch(podcastRepositoryProvider).fetchEpisode(id);
});

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key, required this.episodeId});

  final String episodeId;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_ensurePlaying);
  }

  Future<void> _ensurePlaying() async {
    final episode =
        await ref.read(podcastRepositoryProvider).fetchEpisode(widget.episodeId);
    final show =
        await ref.read(podcastRepositoryProvider).fetchShow(episode.showId);
    final current = ref.read(playerProvider).episode?.id;
    if (current != episode.id) {
      await ref.read(playerProvider.notifier).playEpisode(episode, show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final player = ref.watch(playerProvider);
    final episodeAsync = ref.watch(episodeProvider(widget.episodeId));

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Now playing',
          variant: MetricsTextVariant.headlineSmall,
        ),
        actions: [
          IconButton(
            tooltip: 'Share',
            onPressed: () {
              final episode = episodeAsync.asData?.value;
              if (episode == null) return;
              SharePlus.instance.share(
                ShareParams(
                  text:
                      '${episode.title}\nhttps://nairametrics.com/podcasts/${episode.id}',
                ),
              );
            },
            icon: const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: episodeAsync.when(
        loading: () => const MetricsLoadingState(),
        error: (_, _) => const MetricsErrorState(message: 'Episode not found.'),
        data: (episode) {
          final duration = player.duration.inSeconds == 0
              ? Duration(seconds: episode.durationSeconds)
              : player.duration;
          final max = duration.inMilliseconds.toDouble().clamp(1, double.infinity);
          return ListView(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            children: [
              MetricsText(
                player.show?.title ?? 'Podcast',
                variant: MetricsTextVariant.labelMedium,
                tone: MetricsTextTone.link,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(
                episode.title,
                variant: MetricsTextVariant.headlineLarge,
              ),
              const SizedBox(height: MetricsSpacing.lg),
              Slider(
                value: player.position.inMilliseconds
                    .clamp(0, max.toInt())
                    .toDouble(),
                max: max.toDouble(),
                onChanged: (value) {
                  ref
                      .read(playerProvider.notifier)
                      .seek(Duration(milliseconds: value.round()));
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MetricsText(
                    formatDuration(player.position),
                    tone: MetricsTextTone.secondary,
                  ),
                  MetricsText(
                    formatDuration(duration),
                    tone: MetricsTextTone.secondary,
                  ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Back 15 seconds',
                    onPressed: () => ref.read(playerProvider.notifier).skip(-15),
                    icon: const Icon(Icons.replay),
                    iconSize: 32,
                  ),
                  IconButton(
                    tooltip: player.playing ? 'Pause' : 'Play',
                    onPressed: () => ref.read(playerProvider.notifier).toggle(),
                    icon: Icon(
                      player.playing
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                    iconSize: 64,
                    color: colors.bgAccent,
                  ),
                  IconButton(
                    tooltip: 'Forward 30 seconds',
                    onPressed: () => ref.read(playerProvider.notifier).skip(30),
                    icon: const Icon(Icons.forward_30),
                    iconSize: 32,
                  ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.md),
              Wrap(
                spacing: MetricsSpacing.sm,
                children: [
                  for (final speed in [0.75, 1.0, 1.25, 1.5, 2.0])
                    ChoiceChip(
                      label: MetricsText(
                        '${speed}x',
                        variant: MetricsTextVariant.labelMedium,
                      ),
                      selected: player.speed == speed,
                      onSelected: (_) =>
                          ref.read(playerProvider.notifier).setSpeed(speed),
                    ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              const MetricsText(
                'Key takeaways',
                variant: MetricsTextVariant.headlineSmall,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              for (final takeaway in episode.takeaways)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline),
                  title: MetricsText(takeaway),
                ),
              const SizedBox(height: MetricsSpacing.lg),
              const MetricsText(
                'Chapters',
                variant: MetricsTextVariant.headlineSmall,
              ),
              for (final chapter in episode.chapters)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: MetricsText(chapter.title),
                  subtitle: MetricsText(
                    formatDuration(Duration(seconds: chapter.startSeconds)),
                    tone: MetricsTextTone.secondary,
                  ),
                  onTap: () => ref
                      .read(playerProvider.notifier)
                      .seek(Duration(seconds: chapter.startSeconds)),
                ),
              if (episode.relatedStoryId != null) ...[
                const SizedBox(height: MetricsSpacing.lg),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const MetricsText('Related story'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push('/news/story/${episode.relatedStoryId}'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
