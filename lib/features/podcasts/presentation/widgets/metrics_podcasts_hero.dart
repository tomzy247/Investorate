import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../domain/podcast.dart';
import 'metrics_podcast_artwork.dart';

/// Asset path for the podcasts home header mesh background.
const podcastsHeaderBackgroundAsset =
    'assets/images/podcasts_header_bg.png';

const podcastsContinueCardBackgroundAsset =
    'assets/images/podcasts_continue_card_bg.png';

/// Podcasts home — header image, category chips, continue listening.
class MetricsPodcastsHero extends StatelessWidget {
  const MetricsPodcastsHero({
    super.key,
    required this.category,
    required this.onCategorySelected,
    this.continueEpisode,
    this.continueShow,
    this.continuePosition = Duration.zero,
    this.continueDuration = Duration.zero,
    this.onContinueOpen,
    this.onContinuePlay,
    this.onSearch,
    this.onProfile,
  });

  final PodcastCategory category;
  final ValueChanged<PodcastCategory> onCategorySelected;
  final PodcastEpisode? continueEpisode;
  final PodcastShow? continueShow;
  final Duration continuePosition;
  final Duration continueDuration;
  final VoidCallback? onContinueOpen;
  final VoidCallback? onContinuePlay;
  final VoidCallback? onSearch;
  final VoidCallback? onProfile;

  static const _titleNavy = Color(0xFF0A1628);
  static const _chipSelected = Color(0xFF0A1628);
  static const _cardNavy = Color(0xFF06162E);
  static const _cardSubtle = Color(0xFFB8BFCB);
  static const _progressFill = Color(0xFFF7A028);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    const chipCategories = [
      PodcastCategory.all,
      PodcastCategory.morningBrief,
      PodcastCategory.marketClose,
      PodcastCategory.interview,
    ];

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(podcastsHeaderBackgroundAsset),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        0,
        top + MetricsSpacing.sm,
        0,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            child: Row(
              children: [
                const Expanded(
                  child: MetricsText(
                    'Podcasts',
                    variant: MetricsTextVariant.pageTitle,
                    color: _titleNavy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                _HeaderCircleButton(
                  icon: Icons.search_rounded,
                  iconColor: _titleNavy,
                  onPressed: onSearch,
                ),
                const SizedBox(width: MetricsSpacing.sm),
                _HeaderCircleButton(
                  icon: Icons.person_outline_rounded,
                  iconColor: const Color(0xFF2563EB),
                  onPressed: onProfile,
                ),
              ],
            ),
          ),
          const SizedBox(height: MetricsSpacing.lg),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (var i = 0; i < chipCategories.length; i++) ...[
                  if (i > 0) const SizedBox(width: MetricsSpacing.sm),
                  _CategoryChip(
                    label: chipCategories[i].label,
                    selected: category == chipCategories[i],
                    onTap: () => onCategorySelected(chipCategories[i]),
                  ),
                ],
              ],
            ),
          ),
          if (continueEpisode != null &&
              continueShow != null &&
              onContinueOpen != null &&
              onContinuePlay != null) ...[
            const SizedBox(height: MetricsSpacing.lg),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: MetricsSpacing.none),
              child: _ContinueListeningCard(
                episode: continueEpisode!,
                show: continueShow!,
                position: continuePosition,
                duration: continueDuration,
                onOpen: onContinueOpen!,
                onPlay: onContinuePlay!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.iconColor,
    this.onPressed,
  });

  final IconData icon;
  final Color iconColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MetricsPodcastsHero._chipSelected : Colors.white,
      elevation: selected ? 0 : 0,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? null
                : Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: selected
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: MetricsText(
            label,
            variant: MetricsTextVariant.labelLarge,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : MetricsPodcastsHero._titleNavy,
          ),
        ),
      ),
    );
  }
}

class _ContinueListeningCard extends StatelessWidget {
  const _ContinueListeningCard({
    required this.episode,
    required this.show,
    required this.position,
    required this.duration,
    required this.onOpen,
    required this.onPlay,
  });

  final PodcastEpisode episode;
  final PodcastShow show;
  final Duration position;
  final Duration duration;
  final VoidCallback onOpen;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final totalSeconds =
        duration.inSeconds > 0 ? duration.inSeconds : episode.durationSeconds;
    final progress = totalSeconds == 0
        ? 0.0
        : (position.inSeconds / totalSeconds).clamp(0.0, 1.0);
    final remaining = Duration(
      seconds: (totalSeconds - position.inSeconds).clamp(0, totalSeconds),
    );
    final minsLeft = (remaining.inSeconds / 60).ceil();

    return Material(
      color: Colors.transparent,
      elevation: 8,
      shadowColor: MetricsPodcastsHero._titleNavy.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            image: const DecorationImage(
              image: AssetImage(podcastsContinueCardBackgroundAsset),
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(36, 20, 36, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MetricsPodcastContinueArtwork(size: 72),
                    const SizedBox(width: MetricsSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetricsText(
                            'CONTINUE LISTENING • $minsLeft MIN LEFT',
                            variant: MetricsTextVariant.labelSmall,
                            color: MetricsPodcastsHero._cardSubtle,
                            fontWeight: FontWeight.w700,
                          ),
                          const SizedBox(height: 6),
                          MetricsText(
                            episode.title,
                            variant: MetricsTextVariant.titleLarge,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          MetricsText(
                            episode.episodeNumber == null
                                ? show.title
                                : '${show.title} • Ep ${episode.episodeNumber}',
                            variant: MetricsTextVariant.bodyMedium,
                            color: MetricsPodcastsHero._cardSubtle
                                .withValues(alpha: 0.85),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MetricsSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetricsText(
                            '${formatDurationClock(position)} / ${formatDurationClock(Duration(seconds: totalSeconds))}',
                            variant: MetricsTextVariant.labelMedium,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          const SizedBox(height: 10),
                          _ContinueProgressBar(progress: progress),
                        ],
                      ),
                    ),
                    const SizedBox(width: MetricsSpacing.md),
                    _ContinuePlayButton(onPressed: onPlay),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueProgressBar extends StatelessWidget {
  const _ContinueProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        width: double.infinity,
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          minHeight: 6,
          backgroundColor: Colors.white.withValues(alpha: 0.28),
          color: MetricsPodcastsHero._progressFill,
        ),
      ),
    );
  }
}

class _ContinuePlayButton extends StatelessWidget {
  const _ContinuePlayButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            Icons.play_arrow_rounded,
            color: MetricsPodcastsHero._cardNavy,
            size: 34,
          ),
        ),
      ),
    );
  }
}