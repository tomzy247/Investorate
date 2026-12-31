import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../domain/podcast.dart';
import 'metrics_podcast_artwork.dart';

class MetricsPodcastShowEpisodeRow extends ConsumerWidget {
  const MetricsPodcastShowEpisodeRow({
    super.key,
    required this.episode,
    required this.show,
    required this.onTap,
    required this.onPlay,
  });

  final PodcastEpisode episode;
  final PodcastShow show;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final prefs = ref.watch(prefsProvider);
    final listened = prefs.listenPosition(episode.id);
    final total = episode.durationSeconds;
    final progress = total == 0 ? 0.0 : (listened / total).clamp(0.0, 1.0);
    final minsTotal = total ~/ 60;
    final minsLeft = ((total - listened) / 60).ceil().clamp(0, minsTotal);
    final meta = listened > 30
        ? '${formatPodcastShortDate(episode.publishedAt)} · $minsTotal min · $minsLeft min left'
        : '${formatPodcastShortDate(episode.publishedAt)} · $minsTotal min';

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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      meta,
                      variant: MetricsTextVariant.labelMedium,
                      tone: MetricsTextTone.secondary,
                    ),
                    if (listened > 30) ...[
                      const SizedBox(height: MetricsSpacing.sm),
                      ClipRRect(
                        borderRadius: MetricsRadius.fullAll,
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: colors.bgSubtle,
                          color: colors.bgAccent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: MetricsSpacing.sm),
              Material(
                color: colors.bgHighlight.withValues(alpha: 0.4),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPlay,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: colors.bgAccent,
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