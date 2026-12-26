import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_avatar_button.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/video.dart';

class VideosFeedScreen extends ConsumerStatefulWidget {
  const VideosFeedScreen({super.key, this.initialVideoId});

  final String? initialVideoId;

  @override
  ConsumerState<VideosFeedScreen> createState() => _VideosFeedScreenState();
}

class _VideosFeedScreenState extends ConsumerState<VideosFeedScreen> {
  PageController? _pageController;
  int _index = 0;

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(videoFeedProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: GoRouter.of(context).routerDelegate,
        builder: (context, _) {
          // IndexedStack disables tickers for offstage tabs, including on web
          // hash routes where uri.path can stay "/".
          final tabVisible = TickerMode.of(context);
          return feed.when(
            loading: () => const MetricsLoadingState(label: 'Loading videos'),
            error: (_, _) => MetricsErrorState(
              message: 'Videos could not be loaded.',
              onRetry: () => ref.invalidate(videoFeedProvider),
            ),
            data: (videos) {
              if (videos.isEmpty) {
                return const MetricsEmptyState(
                  title: 'No videos yet',
                  message:
                      'NMTV clips will appear here when they are published.',
                );
              }
              final initialIndex = widget.initialVideoId == null
                  ? 0
                  : videos
                      .indexWhere((video) => video.id == widget.initialVideoId);
              final startIndex = initialIndex < 0 ? 0 : initialIndex;
              if (_pageController == null) {
                _index = startIndex;
                _pageController = PageController(initialPage: startIndex);
              }

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: videos.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  return VideoPage(
                    video: videos[index],
                    position: index,
                    active: tabVisible && index == _index,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class VideoPage extends ConsumerStatefulWidget {
  const VideoPage({
    super.key,
    required this.video,
    required this.position,
    required this.active,
  });

  final NmtvVideo video;
  final int position;
  final bool active;

  @override
  ConsumerState<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends ConsumerState<VideoPage> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;
  bool _initializing = false;
  int _initGeneration = 0;
  bool _userPaused = false;
  bool _blockedByDataSaver = false;
  bool _started = false;
  bool _halfway = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      unawaited(_init());
    }
  }

  @override
  void didUpdateWidget(covariant VideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && _controller == null && !_failed && !_initializing) {
      unawaited(_init());
      return;
    }
    if (oldWidget.active != widget.active) {
      unawaited(_syncPlayback());
    }
  }

  @override
  void dispose() {
    _initGeneration++;
    _controller?.removeListener(_onTick);
    unawaited(_controller?.dispose() ?? Future<void>.value());
    super.dispose();
  }

  Future<VideoPlayerController> _open(String url) async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize().timeout(const Duration(seconds: 8));
      return controller;
    } catch (_) {
      unawaited(controller.dispose());
      rethrow;
    }
  }

  Future<void> _init() async {
    if (_initializing || _controller != null || _failed) return;
    _initializing = true;
    final generation = ++_initGeneration;
    VideoPlayerController? controller;
    final primaryUrl = kIsWeb ? widget.video.mp4Url : widget.video.hlsUrl;
    final fallbackUrl = kIsWeb ? widget.video.hlsUrl : widget.video.mp4Url;
    try {
      try {
        controller = await _open(primaryUrl);
      } catch (_) {
        controller = await _open(fallbackUrl);
      }
      if (!mounted || generation != _initGeneration) {
        unawaited(controller.dispose());
        return;
      }
      _controller = controller;
      await controller.setLooping(true);
      controller.addListener(_onTick);
      if (!mounted) return;
      setState(() => _ready = true);
      await _syncPlayback();
    } catch (_) {
      unawaited(controller?.dispose() ?? Future<void>.value());
      if (!mounted || generation != _initGeneration) return;
      setState(() => _failed = true);
    } finally {
      if (generation == _initGeneration) {
        _initializing = false;
      }
    }
  }

  Future<bool> _allowAutoplay() async {
    final dataSaver = ref.read(settingsProvider).dataSaver;
    if (!dataSaver) return true;
    try {
      final results = await Connectivity().checkConnectivity();
      final onWifi = results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet);
      return onWifi;
    } catch (_) {
      return false;
    }
  }

  Future<void> _syncPlayback() async {
    final controller = _controller;
    if (controller == null || !_ready) return;

    if (!widget.active) {
      await controller.pause();
      return;
    }

    final soundUnlocked = ref.read(videoPlaybackPrefsProvider).soundUnlocked;
    await controller.setVolume(soundUnlocked ? 1 : 0);

    if (_userPaused) return;

    final allow = await _allowAutoplay();
    if (!mounted) return;
    if (!allow) {
      setState(() => _blockedByDataSaver = true);
      await controller.pause();
      return;
    }

    setState(() => _blockedByDataSaver = false);
    await ref.read(playerProvider.notifier).pauseForVideo();
    await controller.play();
    _trackStart();
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    final position = controller.value.position;
    if (duration.inMilliseconds <= 0) return;

    if (!_halfway && position.inMilliseconds >= duration.inMilliseconds * 0.5) {
      _halfway = true;
      ref.read(analyticsProvider).track(
            'video_50',
            tab: 'videos',
            position: widget.position,
            properties: {'video_id': widget.video.id},
          );
    }
    if (!_completed &&
        position.inMilliseconds >= duration.inMilliseconds * 0.95) {
      _completed = true;
      ref.read(analyticsProvider).track(
            'video_complete',
            tab: 'videos',
            position: widget.position,
            properties: {'video_id': widget.video.id},
          );
    }
    if (mounted) setState(() {});
  }

  void _trackStart() {
    if (_started) return;
    _started = true;
    ref.read(analyticsProvider).track(
          'video_start',
          tab: 'videos',
          position: widget.position,
          properties: {'video_id': widget.video.id},
        );
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null || !_ready) return;
    if (controller.value.isPlaying) {
      _userPaused = true;
      await controller.pause();
    } else {
      _userPaused = false;
      _blockedByDataSaver = false;
      await ref.read(playerProvider.notifier).pauseForVideo();
      await controller.play();
      _trackStart();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleMute() async {
    final controller = _controller;
    if (controller == null) return;
    final prefs = ref.read(videoPlaybackPrefsProvider);
    if (!prefs.soundUnlocked || controller.value.volume == 0) {
      await ref.read(videoPlaybackPrefsProvider.notifier).unlockSound();
      await controller.setVolume(1);
    } else {
      await controller.setVolume(0);
    }
    if (mounted) setState(() {});
  }

  Future<void> _requireSignIn() async {
    await context.push('/auth?reason=Sign in to save videos and sync your list.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final engagement = ref.watch(videoEngagementProvider);
    final playback = ref.watch(videoPlaybackPrefsProvider);
    final liked = engagement.likedIds.contains(widget.video.id);
    final saved = engagement.savedIds.contains(widget.video.id);
    final controller = _controller;
    final playing = controller?.value.isPlaying ?? false;
    final muted = !_ready || (controller?.value.volume ?? 0) == 0;
    final position = controller?.value.position ?? Duration.zero;
    final duration = controller?.value.duration ??
        Duration(seconds: widget.video.durationSeconds);
    final caption = playback.captionsEnabled
        ? widget.video.captionAt(position)
        : '';
    final maxMs = duration.inMilliseconds.toDouble().clamp(1, double.infinity);

    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Colors.black),
          if (_ready && controller != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            )
          else
            Image.network(
              widget.video.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
          ),
          if (!_ready && !_failed)
            const Center(child: CircularProgressIndicator()),
          if (_failed)
            const Center(
              child: MetricsText(
                'This video could not be played.',
                color: Colors.white,
              ),
            ),
          if (_ready && !playing)
            Center(
              child: Icon(
                _blockedByDataSaver
                    ? Icons.wifi_off
                    : Icons.play_circle_filled,
                size: 72,
                color: Colors.white,
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                MetricsSpacing.lg,
                MetricsSpacing.sm,
                MetricsSpacing.sm,
                MetricsSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MetricsText(
                        'NMTV',
                        variant: MetricsTextVariant.labelLarge,
                        color: colors.bgHighlight,
                      ),
                      const Spacer(),
                      MetricsAvatarButton(
                        size: 32,
                        onPressed: () => context.push('/profile'),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (caption.isNotEmpty)
                    Align(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: MetricsSpacing.md),
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.md,
                          vertical: MetricsSpacing.sm,
                        ),
                        color: Colors.black54,
                        child: MetricsText(
                          caption,
                          variant: MetricsTextVariant.titleMedium,
                          color: Colors.white,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MetricsText(
                              widget.video.category.label.toUpperCase(),
                              variant: MetricsTextVariant.labelMedium,
                              color: colors.bgHighlight,
                            ),
                            const SizedBox(height: MetricsSpacing.sm),
                            MetricsText(
                              widget.video.title,
                              variant: MetricsTextVariant.headlineSmall,
                              color: Colors.white,
                            ),
                            const SizedBox(height: MetricsSpacing.sm),
                            MetricsText(
                              widget.video.description,
                              color: Colors.white70,
                            ),
                            if (widget.video.relatedStoryId != null) ...[
                              const SizedBox(height: MetricsSpacing.md),
                              TextButton(
                                onPressed: () => context.push(
                                  '/news/story/${widget.video.relatedStoryId}',
                                ),
                                child: const MetricsText(
                                  'Read the story',
                                  variant: MetricsTextVariant.labelLarge,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                            if (_blockedByDataSaver)
                              const MetricsText(
                                'Data saver is on. Connect to Wi-Fi or tap play.',
                                variant: MetricsTextVariant.labelMedium,
                                color: Colors.white70,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          _ActionButton(
                            tooltip: liked ? 'Unlike' : 'Like',
                            icon: liked ? Icons.favorite : Icons.favorite_border,
                            label:
                                '${widget.video.likeCount + (liked ? 1 : 0)}',
                            onPressed: () => ref
                                .read(videoEngagementProvider.notifier)
                                .toggleLike(widget.video.id),
                          ),
                          _ActionButton(
                            tooltip: saved ? 'Remove saved video' : 'Save video',
                            icon: saved
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            label: saved ? 'Saved' : 'Save',
                            onPressed: () async {
                              final ok = await ref
                                  .read(videoEngagementProvider.notifier)
                                  .toggleSave(widget.video.id);
                              if (!ok && context.mounted) {
                                await _requireSignIn();
                              }
                            },
                          ),
                          _ActionButton(
                            tooltip: 'Share',
                            icon: Icons.ios_share,
                            label: 'Share',
                            onPressed: () {
                              ref.read(analyticsProvider).track(
                                    'video_share',
                                    tab: 'videos',
                                    position: widget.position,
                                    properties: {'video_id': widget.video.id},
                                  );
                              SharePlus.instance.share(
                                ShareParams(
                                  text:
                                      '${widget.video.title}\nhttps://nairametrics.com/videos/${widget.video.id}',
                                ),
                              );
                            },
                          ),
                          _ActionButton(
                            tooltip: muted ? 'Unmute' : 'Mute',
                            icon: muted ? Icons.volume_off : Icons.volume_up,
                            label: muted ? 'Muted' : 'Sound',
                            onPressed: _toggleMute,
                          ),
                          _ActionButton(
                            tooltip: playback.captionsEnabled
                                ? 'Turn captions off'
                                : 'Turn captions on',
                            icon: playback.captionsEnabled
                                ? Icons.closed_caption
                                : Icons.closed_caption_off,
                            label: 'CC',
                            onPressed: () => ref
                                .read(videoPlaybackPrefsProvider.notifier)
                                .setCaptionsEnabled(!playback.captionsEnabled),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Slider(
                    value: position.inMilliseconds
                        .clamp(0, maxMs.toInt())
                        .toDouble(),
                    max: maxMs.toDouble(),
                    onChanged: (value) {
                      unawaited(
                        controller?.seekTo(
                              Duration(milliseconds: value.round()),
                            ) ??
                            Future<void>.value(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MetricsSpacing.xs),
      child: Column(
        children: [
          IconButton(
            tooltip: tooltip,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white),
          ),
          MetricsText(
            label,
            variant: MetricsTextVariant.labelSmall,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
