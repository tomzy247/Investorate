import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../../../core/widgets/metrics_ticker_chip.dart';
import '../../data/mock_podcast_data.dart';
import '../../domain/podcast.dart';
import 'metrics_podcast_artwork.dart';

/// Collapsed peek height (fraction of screen).
const podcastPlayerSheetPeek = 0.13;

const podcastPlayerSheetMid = 0.52;

const podcastPlayerSheetExpanded = 0.92;

class MetricsPodcastPlayerPanel extends ConsumerWidget {
  const MetricsPodcastPlayerPanel({
    super.key,
    required this.scrollController,
    required this.episode,
    required this.show,
    required this.tabIndex,
    required this.onTabChanged,
  });

  final ScrollController scrollController;
  final PodcastEpisode episode;
  final PodcastShow show;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;

  static const _tabs = ['Takeaways', 'Chapters', 'Up next'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Material(
      elevation: 12,
      shadowColor: Colors.black26,
      color: colors.bgSurface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(MetricsRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: MetricsSpacing.sm),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: MetricsSpacing.xs),
          Center(
            child: MetricsText(
              'Swipe up for ${_tabs[tabIndex].toLowerCase()}',
              variant: MetricsTextVariant.labelSmall,
              tone: MetricsTextTone.tertiary,
            ),
          ),
          const SizedBox(height: MetricsSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTabChanged(i),
                    child: Column(
                      children: [
                        MetricsText(
                          _tabs[i],
                          variant: MetricsTextVariant.titleMedium,
                          fontWeight:
                              tabIndex == i ? FontWeight.w800 : FontWeight.w500,
                          tone: tabIndex == i
                              ? MetricsTextTone.primary
                              : MetricsTextTone.secondary,
                        ),
                        const SizedBox(height: MetricsSpacing.sm),
                        Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(
                            horizontal: MetricsSpacing.lg,
                          ),
                          decoration: BoxDecoration(
                            color: tabIndex == i
                                ? const Color(0xFF0A1628)
                                : Colors.transparent,
                            borderRadius: MetricsRadius.fullAll,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 1),
          ...switch (tabIndex) {
            0 => _takeawayWidgets(context, episode.takeaways),
            1 => _chapterWidgets(context, ref, episode),
            2 => _upNextWidgets(context, ref, episode, show),
            _ => <Widget>[],
          },
          const SizedBox(height: MetricsSpacing.xxxl),
        ],
      ),
    );
  }
}

List<Widget> _takeawayWidgets(BuildContext context, List<String> takeaways) {
  return [
    for (var index = 0; index < takeaways.length; index++) ...[
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MetricsSpacing.lg,
          vertical: MetricsSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.bgAccent,
                shape: BoxShape.circle,
              ),
              child: MetricsText(
                '${index + 1}',
                color: context.colors.textOnAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: MetricsSpacing.md),
            Expanded(
              child: MetricsText(
                takeaways[index],
                variant: MetricsTextVariant.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    ],
  ];
}

List<Widget> _chapterWidgets(
  BuildContext context,
  WidgetRef ref,
  PodcastEpisode episode,
) {
  final colors = context.colors;
  final position = ref.watch(playerProvider).position.inSeconds;
  final activeIndex = chapterIndexAt(episode.chapters, position);
  final playing = ref.watch(playerProvider).playing;

  return [
    for (var index = 0; index < episode.chapters.length; index++)
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MetricsSpacing.lg,
          vertical: MetricsSpacing.xs,
        ),
        child: _ChapterRow(
          chapter: episode.chapters[index],
          episode: episode,
          index: index,
          active: index == activeIndex,
          playing: playing,
          colors: colors,
          onSeek: () => ref.read(playerProvider.notifier).seek(
                Duration(seconds: episode.chapters[index].startSeconds),
              ),
        ),
      ),
  ];
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.episode,
    required this.index,
    required this.active,
    required this.playing,
    required this.colors,
    required this.onSeek,
  });

  final PodcastChapter chapter;
  final PodcastEpisode episode;
  final int index;
  final bool active;
  final bool playing;
  final MetricsColors colors;
  final VoidCallback onSeek;

  @override
  Widget build(BuildContext context) {
    final durationMin = chapterDurationSeconds(episode.chapters, index) ~/ 60;
    final timeLabel =
        formatDurationClock(Duration(seconds: chapter.startSeconds));

    return Material(
      color: active ? colors.bgHighlight.withValues(alpha: 0.35) : Colors.transparent,
      borderRadius: MetricsRadius.lgAll,
      child: InkWell(
        borderRadius: MetricsRadius.lgAll,
        onTap: onSeek,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.md,
            vertical: MetricsSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: MetricsSpacing.sm,
                  vertical: MetricsSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: active ? colors.bgAccent : colors.bgSubtle,
                  borderRadius: MetricsRadius.smAll,
                ),
                child: MetricsText(
                  timeLabel,
                  variant: MetricsTextVariant.labelSmall,
                  fontWeight: FontWeight.w700,
                  color: active ? colors.textOnAccent : colors.textSecondary,
                ),
              ),
              const SizedBox(width: MetricsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetricsText(
                      chapter.title,
                      variant: MetricsTextVariant.titleMedium,
                      fontWeight: FontWeight.w700,
                      color: active ? colors.textLink : null,
                    ),
                    MetricsText(
                      active && playing
                          ? 'Now playing · $durationMin min'
                          : '$durationMin min',
                      variant: MetricsTextVariant.labelMedium,
                      tone: MetricsTextTone.secondary,
                    ),
                  ],
                ),
              ),
              if (active && playing)
                Icon(Icons.pause_rounded, color: colors.bgAccent),
            ],
          ),
        ),
      ),
    );
  }
}

List<Widget> _upNextWidgets(
  BuildContext context,
  WidgetRef ref,
  PodcastEpisode current,
  PodcastShow show,
) {
  final colors = context.colors;
  final player = ref.watch(playerProvider);
  final prefs = ref.watch(podcastPlaybackPrefsProvider);
  final queue =
      mockEpisodes.where((e) => e.id != current.id).take(4).toList();

  return [
    Padding(
      padding: const EdgeInsets.all(MetricsSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(MetricsSpacing.md),
        decoration: BoxDecoration(
          color: colors.bgHighlight.withValues(alpha: 0.35),
          borderRadius: MetricsRadius.lgAll,
        ),
        child: Row(
          children: [
            MetricsPodcastArtwork(
              variant: show.artworkVariant,
              size: 48,
              borderRadius: MetricsRadius.mdAll,
            ),
            const SizedBox(width: MetricsSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricsText(
                    'NOW PLAYING',
                    variant: MetricsTextVariant.labelSmall,
                    color: colors.textLink,
                    fontWeight: FontWeight.w800,
                  ),
                  MetricsText(
                    current.title,
                    variant: MetricsTextVariant.titleMedium,
                    fontWeight: FontWeight.w800,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => ref.read(playerProvider.notifier).toggle(),
              icon: Icon(
                player.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: colors.bgAccent,
              ),
            ),
          ],
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
      child: Row(
        children: [
          MetricsText(
            'Next in queue · ${queue.length}',
            variant: MetricsTextVariant.titleMedium,
            fontWeight: FontWeight.w800,
          ),
          const Spacer(),
          TextButton(
            onPressed: () {},
            child: MetricsText(
              'Clear',
              color: colors.textLink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
    for (final item in queue)
      Padding(
        padding: const EdgeInsets.fromLTRB(
          MetricsSpacing.lg,
          MetricsSpacing.sm,
          MetricsSpacing.lg,
          0,
        ),
        child: _QueueRow(episode: item),
      ),
    Padding(
      padding: const EdgeInsets.all(MetricsSpacing.lg),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetricsText(
                  'Autoplay similar episodes',
                  variant: MetricsTextVariant.titleMedium,
                  fontWeight: FontWeight.w800,
                ),
                SizedBox(height: MetricsSpacing.xs),
                MetricsText(
                  'When your queue ends',
                  tone: MetricsTextTone.secondary,
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: prefs.autoplaySimilar,
            onChanged: ref
                .read(podcastPlaybackPrefsProvider.notifier)
                .setAutoplaySimilar,
          ),
        ],
      ),
    ),
  ];
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.episode});

  final PodcastEpisode episode;

  @override
  Widget build(BuildContext context) {
    final show = showForId(episode.showId);
    final minutes = episode.durationSeconds ~/ 60;

    return Row(
      children: [
        MetricsPodcastArtwork(
          variant: show.artworkVariant,
          size: 48,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              MetricsText(
                '${show.title} · $minutes min',
                tone: MetricsTextTone.secondary,
              ),
            ],
          ),
        ),
        const Icon(Icons.drag_handle_rounded, color: Color(0xFF94A3B8)),
      ],
    );
  }
}

double _tickerChange(String ticker) {
  return switch (ticker) {
    'GTCO' => 3.12,
    'ZENITHBANK' => 2.4,
    _ => 0.0,
  };
}

List<Widget> buildMentionedChips(PodcastEpisode episode) {
  if (episode.mentionedTickers.isEmpty) return [];
  return [
    const MetricsText(
      'Mentioned',
      variant: MetricsTextVariant.labelLarge,
      fontWeight: FontWeight.w700,
    ),
    const SizedBox(width: MetricsSpacing.sm),
    for (final ticker in episode.mentionedTickers)
      Padding(
        padding: const EdgeInsets.only(right: MetricsSpacing.sm),
        child: MetricsTickerChip(
          ticker: ticker,
          change: _tickerChange(ticker),
        ),
      ),
  ];
}