import 'dart:ui';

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
import '../domain/podcast.dart';
import 'show_screen.dart';
import 'widgets/metrics_podcast_artwork.dart';
import 'widgets/metrics_podcast_playback_settings_sheet.dart';
import 'widgets/metrics_podcast_player_panel.dart';
import 'widgets/metrics_podcasts_hero.dart';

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
  int _tabIndex = 0;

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
    if (ref.read(playerProvider).episode?.id != episode.id) {
      await ref.read(playerProvider.notifier).playEpisode(episode, show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerProvider);
    final episodeAsync = ref.watch(episodeProvider(widget.episodeId));

    return Scaffold(
      body: episodeAsync.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.podcasts,
            ),
        error: (_, _) => const MetricsErrorState(message: 'Episode not found.'),
        data: (episode) {
          final showAsync = ref.watch(showProvider(episode.showId));
          return showAsync.when(
            loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.podcasts,
            ),
            error: (_, _) =>
                const MetricsErrorState(message: 'Show not found.'),
            data: (show) {
          final activeShow = player.show ?? show;

          final duration = player.duration.inSeconds == 0
              ? Duration(seconds: episode.durationSeconds)
              : player.duration;
          final progress = duration.inSeconds == 0
              ? 0.0
              : player.position.inSeconds / duration.inSeconds;
          final chapter = chapterAtPosition(
            episode.chapters,
            player.position.inSeconds,
          );
          final chapterNum = chapter == null
              ? 1
              : chapterIndexAt(episode.chapters, player.position.inSeconds) + 1;
          final remaining = duration - player.position;

          final peekHeight =
              MediaQuery.sizeOf(context).height * podcastPlayerSheetPeek;

          return Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(bottom: peekHeight),
                  child: _PlayerTop(
                    episode: episode,
                    show: activeShow,
                    progress: progress.clamp(0.0, 1.0),
                    duration: duration,
                    remaining: remaining,
                    chapterLabel: chapter == null
                        ? null
                        : 'Ch $chapterNum · ${chapter.title}',
                    speed: player.speed,
                    playing: player.playing,
                    onClose: () => context.pop(),
                    onSettings: () =>
                        showPodcastPlaybackSettingsSheet(context),
                  ),
                ),
              ),
              DraggableScrollableSheet(
                initialChildSize: podcastPlayerSheetPeek,
                minChildSize: podcastPlayerSheetPeek,
                maxChildSize: podcastPlayerSheetExpanded,
                snap: true,
                snapSizes: const [
                  podcastPlayerSheetPeek,
                  podcastPlayerSheetMid,
                  podcastPlayerSheetExpanded,
                ],
                builder: (context, scrollController) {
                  return MetricsPodcastPlayerPanel(
                    scrollController: scrollController,
                    episode: episode,
                    show: activeShow,
                    tabIndex: _tabIndex,
                    onTabChanged: (i) => setState(() => _tabIndex = i),
                  );
                },
              ),
            ],
          );
            },
          );
        },
      ),
    );
  }
}

class _PlayerTop extends ConsumerWidget {
  const _PlayerTop({
    required this.episode,
    required this.show,
    required this.progress,
    required this.duration,
    required this.remaining,
    required this.chapterLabel,
    required this.speed,
    required this.playing,
    required this.onClose,
    required this.onSettings,
  });

  final PodcastEpisode episode;
  final PodcastShow show;
  final double progress;
  final Duration duration;
  final Duration remaining;
  final String? chapterLabel;
  final double speed;
  final bool playing;
  final VoidCallback onClose;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    final position = ref.watch(playerProvider).position;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(podcastsHeaderBackgroundAsset),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            child: Column(
              children: [
                SizedBox(height: top > 0 ? 0 : MetricsSpacing.sm),
                Row(
                  children: [
                    _HeaderCircleBtn(
                      icon: Icons.keyboard_arrow_down_rounded,
                      onPressed: onClose,
                    ),
                    const Spacer(),
                    _HeaderCircleBtn(
                      icon: Icons.more_horiz_rounded,
                      onPressed: onSettings,
                    ),
                  ],
                ),
                const SizedBox(height: MetricsSpacing.sm),
                const MetricsText(
                  'PLAYING FROM',
                  variant: MetricsTextVariant.labelSmall,
                  color: Color(0xFFF59E0B),
                  fontWeight: FontWeight.w800,
                ),
                MetricsText(
                  show.title,
                  variant: MetricsTextVariant.titleLarge,
                  fontWeight: FontWeight.w800,
                ),
                const SizedBox(height: MetricsSpacing.md),
                _PlayerCover(show: show, episode: episode),
                const SizedBox(height: MetricsSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: MetricsText(
                        episode.title,
                        variant: MetricsTextVariant.titleLarge,
                        fontWeight: FontWeight.w800,
                        maxLines: 3,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.favorite_border_rounded),
                    ),
                  ],
                ),
                MetricsText(
                  '${show.title} · Ep ${episode.episodeNumber ?? ''} · ${formatPodcastShortDate(episode.publishedAt)}',
                  variant: MetricsTextVariant.labelMedium,
                  tone: MetricsTextTone.secondary,
                ),
                const SizedBox(height: MetricsSpacing.sm),
                if (episode.mentionedTickers.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: buildMentionedChips(episode),
                    ),
                  ),
                const Spacer(),
                _WaveformSeekBar(
                  progress: progress,
                  onSeek: (value) => ref.read(playerProvider.notifier).seek(
                        Duration(
                          milliseconds:
                              (duration.inMilliseconds * value).round(),
                        ),
                      ),
                ),
                const SizedBox(height: MetricsSpacing.sm),
                Row(
                  children: [
                    MetricsText(
                      formatDurationClock(position),
                      variant: MetricsTextVariant.labelMedium,
                    ),
                    if (chapterLabel != null) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.md,
                          vertical: MetricsSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.bgHighlight.withValues(alpha: 0.5),
                          borderRadius: MetricsRadius.fullAll,
                        ),
                        child: MetricsText(
                          chapterLabel!,
                          variant: MetricsTextVariant.labelSmall,
                          color: colors.textLink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                    ] else
                      const Spacer(),
                    MetricsText(
                      '-${formatDurationClock(remaining)}',
                      variant: MetricsTextVariant.labelMedium,
                      tone: MetricsTextTone.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: MetricsSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ControlChip(
                      label: '${speed}x',
                      onTap: onSettings,
                    ),
                    IconButton(
                      iconSize: 36,
                      onPressed: () =>
                          ref.read(playerProvider.notifier).skip(-15),
                      icon: const Icon(Icons.replay_10),
                    ),
                    Material(
                      color: colors.bgAccent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () =>
                            ref.read(playerProvider.notifier).toggle(),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: colors.textOnAccent,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 36,
                      onPressed: () =>
                          ref.read(playerProvider.notifier).skip(30),
                      icon: const Icon(Icons.forward_30),
                    ),
                    _ControlChip(label: 'CC', onTap: () {}),
                  ],
                ),
                const SizedBox(height: MetricsSpacing.sm),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleBtn extends StatelessWidget {
  const _HeaderCircleBtn({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 26),
        ),
      ),
    );
  }
}

class _PlayerCover extends StatelessWidget {
  const _PlayerCover({required this.show, required this.episode});

  final PodcastShow show;
  final PodcastEpisode episode;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        MetricsPodcastArtwork(
          variant: show.artworkVariant,
          size: 220,
          borderRadius: MetricsRadius.xxlAll,
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MetricsText(
                  'NAIRAMETRICS',
                  variant: MetricsTextVariant.labelSmall,
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
                if (episode.episodeNumber != null)
                  MetricsText(
                    'EP ${episode.episodeNumber}',
                    variant: MetricsTextVariant.labelMedium,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                const Spacer(),
                MetricsText(
                  show.title,
                  variant: MetricsTextVariant.headlineSmall,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WaveformSeekBar extends StatelessWidget {
  const _WaveformSeekBar({
    required this.progress,
    required this.onSeek,
  });

  final double progress;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context) {
  final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          onTapDown: (d) => onSeek((d.localPosition.dx / width).clamp(0.0, 1.0)),
          onHorizontalDragUpdate: (d) =>
              onSeek((d.localPosition.dx / width).clamp(0.0, 1.0)),
          child: SizedBox(
            height: 36,
            child: CustomPaint(
              size: Size(width, 36),
              painter: _WaveformPainter(
                progress: progress,
                active: colors.bgAccent,
                inactive: const Color(0xFFD1D5DB),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.progress,
    required this.active,
    required this.inactive,
  });

  final double progress;
  final Color active;
  final Color inactive;

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 48;
    final barWidth = size.width / barCount * 0.55;
    final gap = size.width / barCount * 0.45;
    final activeIndex = (barCount * progress).floor();

    for (var i = 0; i < barCount; i++) {
      final h = size.height * (0.35 + (i % 5) * 0.12);
      final x = i * (barWidth + gap);
      final y = (size.height - h) / 2;
      final paint = Paint()
        ..color = i <= activeIndex ? active : inactive
        ..strokeWidth = barWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, y), Offset(x, y + h), paint);
    }

    final dotX = size.width * progress;
    canvas.drawCircle(
      Offset(dotX, size.height / 2),
      6,
      Paint()..color = active,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ControlChip extends StatelessWidget {
  const _ControlChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: MetricsRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.fullAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.md,
            vertical: MetricsSpacing.sm,
          ),
          child: MetricsText(
            label,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}