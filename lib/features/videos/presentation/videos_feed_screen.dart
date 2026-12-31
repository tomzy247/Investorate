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
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/video.dart';
import 'widgets/metrics_video_comments_sheet.dart';
import 'widgets/metrics_video_feed_chrome.dart';
import 'widgets/metrics_video_from_story_sheet.dart';
import 'widgets/metrics_video_save_sheets.dart';
import 'widgets/metrics_video_ui_colors.dart';
import '../application/video_collections_notifier.dart';
import '../application/video_pip_notifier.dart';

class VideosFeedScreen extends ConsumerStatefulWidget {
  const VideosFeedScreen({super.key, this.initialVideoId});

  final String? initialVideoId;

  @override
  ConsumerState<VideosFeedScreen> createState() => _VideosFeedScreenState();
}

class _VideosFeedScreenState extends ConsumerState<VideosFeedScreen> {
  PageController? _pageController;
  int _index = 0;
  int _feedTabIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(videoFeedProvider);
    });
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(videoFeedProvider);
    final playback = ref.watch(videoPlaybackPrefsProvider);

    final pageBg = context.videoUi.pageBackground;

    return Scaffold(
      backgroundColor: pageBg,
      body: ListenableBuilder(
        listenable: GoRouter.of(context).routerDelegate,
        builder: (context, _) {
          final tabVisible = TickerMode.of(context);
          return feed.when(
            loading: () => const MetricsLoadingState(
                  skeleton: MetricsLoadingSkeleton.videos,
                ),
            error: (_, _) => MetricsErrorState(
              message: 'Videos could not be loaded.',
              onRetry: () => ref.invalidate(videoFeedProvider),
            ),
            data: (videos) {
              if (videos.isEmpty) {
                return const MetricsEmptyState(
                  title: 'No videos yet',
                  message:
                      'Nairametrics TV clips will appear here when they are published.',
                );
              }
              final initialIndex = widget.initialVideoId == null
                  ? 0
                  : videos.indexWhere(
                      (video) => video.id == widget.initialVideoId,
                    );
              final startIndex = initialIndex < 0 ? 0 : initialIndex;
              if (_pageController == null) {
                _index = startIndex;
                _pageController = PageController(initialPage: startIndex);
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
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
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: MetricsVideoFeedChrome(
                      feedTabIndex: _feedTabIndex,
                      onFeedTabSelected: (index) {
                        setState(() => _feedTabIndex = index);
                      },
                      onSearch: () => context.push('/news/search'),
                      captionsEnabled: playback.captionsEnabled,
                      onToggleCaptions: () => ref
                          .read(videoPlaybackPrefsProvider.notifier)
                          .setCaptionsEnabled(!playback.captionsEnabled),
                    ),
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
  bool _following = false;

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

    if (ref.read(videoPipProvider.notifier).isHoldingVideo(widget.video.id)) {
      await controller.pause();
      return;
    }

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

  Future<void> _seekRelative(int seconds) async {
    final controller = _controller;
    if (controller == null || !_ready) return;
    final duration = controller.value.duration;
    var target = controller.value.position + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;
    await controller.seekTo(target);
    if (mounted) setState(() {});
  }

  Future<void> _unlockSound() async {
    final controller = _controller;
    await ref.read(videoPlaybackPrefsProvider.notifier).unlockSound();
    if (controller != null) {
      await controller.setVolume(1);
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleMute() async {
    final controller = _controller;
    if (controller == null) return;
    final prefs = ref.read(videoPlaybackPrefsProvider);
    if (!prefs.soundUnlocked || controller.value.volume == 0) {
      await _unlockSound();
    } else {
      await controller.setVolume(0);
    }
    if (mounted) setState(() {});
  }

  Future<void> _requireSignIn() async {
    await context.push(
      '/auth?reason=Sign in to save videos and sync your list.',
    );
  }

  Future<void> _retryLoad() async {
    _initGeneration++;
    _controller?.removeListener(_onTick);
    await _controller?.dispose();
    _controller = null;
    if (!mounted) return;
    setState(() {
      _failed = false;
      _ready = false;
      _initializing = false;
    });
    await _init();
  }

  Future<void> _onSavePressed() async {
    if (!ref.read(authProvider).isSignedIn) {
      await _requireSignIn();
      return;
    }
    final saved = await ref
        .read(videoEngagementProvider.notifier)
        .ensureSaved(widget.video.id);
    if (!saved || !mounted) return;
    await ref
        .read(videoCollectionsProvider.notifier)
        .ensureDefaultSave(widget.video.id);
    if (!mounted) return;
    await showVideoSaveToCollectionSheet(
      context: context,
      ref: ref,
      video: widget.video,
    );
  }

  Future<void> _openArticleWithPip(String storyId) async {
    final controller = _controller;
    final position = controller?.value.position ?? Duration.zero;
    final playing = controller?.value.isPlaying ?? false;
    await controller?.pause();
    await ref.read(videoPipProvider.notifier).activate(
          video: widget.video,
          position: position,
          play: playing,
        );
    if (!mounted) return;
    await context.push('/news/story/$storyId?fromVideo=1');
    if (!mounted) return;
    if (!ref.read(videoPipProvider).active) {
      _userPaused = false;
      unawaited(_syncPlayback());
    }
  }

  Future<void> _openReadStory() async {
    final storyId = widget.video.relatedStoryId;
    if (storyId == null) return;
    if (!mounted) return;
    setState(() => _userPaused = true);

    await showVideoFromStorySheet(
      context: context,
      ref: ref,
      storyId: storyId,
      onOpenArticle: () => _openArticleWithPip(storyId),
      onKeepWatching: () {
        _userPaused = false;
        unawaited(_syncPlayback());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vui = context.videoUi;
    final engagement = ref.watch(videoEngagementProvider);
    final playback = ref.watch(videoPlaybackPrefsProvider);
    final liked = engagement.likedIds.contains(widget.video.id);
    final saved = engagement.savedIds.contains(widget.video.id);
    final controller = _controller;
    final playing = controller?.value.isPlaying ?? false;
    final muted = !_ready || (controller?.value.volume ?? 0) == 0;
    final showTapForSound = muted && !playback.soundUnlocked;
    final position = controller?.value.position ?? Duration.zero;
    final duration = controller?.value.duration ??
        Duration(seconds: widget.video.durationSeconds);
    final caption = playback.captionsEnabled
        ? widget.video.captionAt(position)
        : '';
    final maxMs = duration.inMilliseconds.toDouble().clamp(1, double.infinity);
    final pausedOverlay =
        _ready && !playing && !_blockedByDataSaver && !_failed;
    final likeLabel = formatCompactCount(
      widget.video.likeCount + (liked ? 1 : 0),
    );

    return GestureDetector(
      onTap: _togglePlay,
      behavior: HitTestBehavior.opaque,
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
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: vui.videoGradientStops,
                colors: vui.videoGradientColors,
              ),
            ),
          ),
          if (!_ready && !_failed && !_blockedByDataSaver)
            const Center(child: CircularProgressIndicator()),
          if (_failed)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: vui.onVideoSecondary, width: 2),
                      ),
                      child: Icon(
                        Icons.refresh,
                        color: vui.onVideoPrimary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: MetricsSpacing.lg),
                    MetricsText(
                      'This video couldn’t load',
                      variant: MetricsTextVariant.headlineSmall,
                      color: vui.onVideoPrimary,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: MetricsSpacing.sm),
                    MetricsText(
                      'Check your connection and try again, or swipe up for the next video.',
                      variant: MetricsTextVariant.bodyMedium,
                      color: vui.onVideoSecondary,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: MetricsSpacing.xl),
                    TextButton(
                      onPressed: () => unawaited(_retryLoad()),
                      style: TextButton.styleFrom(
                        backgroundColor: vui.errorButtonBackground,
                        foregroundColor: vui.errorButtonForeground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.xl,
                          vertical: MetricsSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: MetricsRadius.fullAll,
                        ),
                      ),
                      child: MetricsText(
                        'Try again',
                        variant: MetricsTextVariant.labelLarge,
                        color: vui.errorButtonForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_blockedByDataSaver)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 96,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _togglePlay,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: vui.overlayPillBackground,
                      borderRadius: MetricsRadius.fullAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MetricsSpacing.md,
                        vertical: MetricsSpacing.sm,
                      ),
                      child: MetricsText(
                        'Data saver on · tap to play',
                        variant: MetricsTextVariant.labelMedium,
                        color: vui.overlayPillForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (showTapForSound && !_blockedByDataSaver)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 96,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _unlockSound,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: vui.overlayPillBackground,
                      borderRadius: MetricsRadius.fullAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MetricsSpacing.md,
                        vertical: MetricsSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.volume_up_outlined,
                            color: vui.overlayPillForeground,
                            size: 18,
                          ),
                          const SizedBox(width: MetricsSpacing.xs),
                          MetricsText(
                            'Tap for sound',
                            variant: MetricsTextVariant.labelMedium,
                            color: vui.overlayPillForeground,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (pausedOverlay)
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TransportButton(
                    icon: Icons.replay_10,
                    scrim: vui.transportScrim,
                    onPressed: () => unawaited(_seekRelative(-10)),
                  ),
                  const SizedBox(width: MetricsSpacing.xl),
                  _TransportButton(
                    icon: Icons.pause_circle_filled,
                    size: 72,
                    scrim: vui.transportScrim,
                    onPressed: _togglePlay,
                  ),
                  const SizedBox(width: MetricsSpacing.xl),
                  _TransportButton(
                    icon: Icons.forward_10,
                    scrim: vui.transportScrim,
                    onPressed: () => unawaited(_seekRelative(10)),
                  ),
                ],
              ),
            )
          else if (!playing && !_failed && !pausedOverlay)
            Center(
              child: Icon(
                Icons.play_circle_filled,
                size: 80,
                color: vui.onVideoPrimary.withValues(alpha: 0.92),
              ),
            ),
          if (caption.isNotEmpty)
            Positioned(
              left: MetricsSpacing.xl,
              right: MetricsSpacing.xl,
              bottom: 280,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(MetricsRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MetricsSpacing.lg,
                      vertical: MetricsSpacing.md,
                    ),
                    child: MetricsText(
                      caption,
                      variant: MetricsTextVariant.titleMedium,
                      color: vui.onVideoPrimary,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            right: MetricsSpacing.sm,
            bottom: 112,
            child: Column(
              children: [
                _ChannelAvatar(
                  onPressed: () => setState(() => _following = !_following),
                  following: _following,
                ),
                const SizedBox(height: MetricsSpacing.md),
                _SideAction(
                  icon: liked ? Icons.favorite : Icons.favorite_border,
                  iconColor:
                      liked ? const Color(0xFFFF4B8B) : vui.sideActionIcon,
                  label: likeLabel,
                  onPressed: () => ref
                      .read(videoEngagementProvider.notifier)
                      .toggleLike(widget.video.id),
                ),
                _SideAction(
                  icon: Icons.mode_comment_outlined,
                  label: formatCompactCount(widget.video.commentCount),
                  onPressed: () => showVideoCommentsSheet(
                    context: context,
                    video: widget.video,
                  ),
                ),
                _SideAction(
                  icon: saved ? Icons.bookmark : Icons.bookmark_border,
                  label: 'Save',
                  onPressed: () => unawaited(_onSavePressed()),
                ),
                _SideAction(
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
                const SizedBox(height: MetricsSpacing.lg),
                _MuteButton(
                  muted: muted,
                  scrim: vui.transportScrim,
                  iconColor: vui.sideActionIcon,
                  onPressed: _toggleMute,
                ),
              ],
            ),
          ),
          Positioned(
            left: MetricsSpacing.lg,
            right: 72,
            bottom: 108,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: MetricsText(
                        widget.video.channelName,
                        variant: MetricsTextVariant.labelLarge,
                        color: vui.onVideoPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.verified,
                      size: 16,
                      color: colors.textLink,
                    ),
                    const SizedBox(width: MetricsSpacing.sm),
                    GestureDetector(
                      onTap: () => setState(() => _following = !_following),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: vui.followBorder),
                          borderRadius: MetricsRadius.fullAll,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: MetricsSpacing.md,
                            vertical: 4,
                          ),
                          child: MetricsText(
                            _following ? 'Following' : 'Follow',
                            variant: MetricsTextVariant.labelSmall,
                            color: vui.onVideoPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MetricsSpacing.sm),
                MetricsText(
                  widget.video.description,
                  color: vui.onVideoPrimary,
                  fontWeight: FontWeight.w500,
                ),
                if (widget.video.hashtags.isNotEmpty) ...[
                  const SizedBox(height: MetricsSpacing.xs),
                  MetricsText(
                    '${widget.video.hashtags.join(' ')} · more',
                    variant: MetricsTextVariant.labelMedium,
                    color: vui.onVideoSecondary,
                  ),
                ],
                if (widget.video.stockChips.isNotEmpty) ...[
                  const SizedBox(height: MetricsSpacing.sm),
                  Wrap(
                    spacing: MetricsSpacing.sm,
                    runSpacing: MetricsSpacing.xs,
                    children: [
                      for (final chip in widget.video.stockChips)
                        _VideoStockPill(chip: chip, vui: vui),
                    ],
                  ),
                ],
                if (widget.video.relatedStoryId != null) ...[
                  const SizedBox(height: MetricsSpacing.md),
                  _ReadStoryBar(
                    storyTitle: widget.video.title,
                    cardBackground: vui.overlayCardBackground,
                    textColor: vui.onVideoPrimary,
                    mutedColor: vui.onVideoSecondary,
                    onTap: () => unawaited(_openReadStory()),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: MetricsSpacing.md,
            right: MetricsSpacing.md,
            bottom: MediaQuery.paddingOf(context).bottom + MetricsSpacing.sm,
            child: Row(
              children: [
                MetricsText(
                  formatDuration(position),
                  variant: MetricsTextVariant.labelSmall,
                  color: vui.onVideoPrimary,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                      overlayShape: SliderComponentShape.noOverlay,
                      activeTrackColor: vui.sliderActive,
                      inactiveTrackColor: vui.sliderInactive,
                      thumbColor: vui.sliderThumb,
                    ),
                    child: Slider(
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
                  ),
                ),
                MetricsText(
                  formatDuration(duration),
                  variant: MetricsTextVariant.labelSmall,
                  color: vui.onVideoPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransportButton extends StatelessWidget {
  const _TransportButton({
    required this.icon,
    required this.onPressed,
    required this.scrim,
    this.size = 48,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color scrim;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scrim,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        iconSize: size,
        onPressed: onPressed,
        icon: Icon(icon, color: context.videoUi.onVideoPrimary),
      ),
    );
  }
}

class _ChannelAvatar extends StatelessWidget {
  const _ChannelAvatar({
    required this.onPressed,
    required this.following,
  });

  final VoidCallback onPressed;
  final bool following;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onPressed,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.bgBrand,
              border: Border.all(color: Colors.white, width: 2),
            ),
            alignment: Alignment.center,
            child: const MetricsText(
              'N',
              variant: MetricsTextVariant.titleMedium,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!following)
            Positioned(
              bottom: -2,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.textLink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.add, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideAction extends StatelessWidget {
  const _SideAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MetricsSpacing.md),
      child: Column(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onPressed,
            icon: Icon(icon, color: iconColor, size: 30),
          ),
          MetricsText(
            label,
            variant: MetricsTextVariant.labelSmall,
            color: context.videoUi.onVideoPrimary,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

class _MuteButton extends StatelessWidget {
  const _MuteButton({
    required this.muted,
    required this.onPressed,
    required this.scrim,
    required this.iconColor,
  });

  final bool muted;
  final VoidCallback onPressed;
  final Color scrim;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scrim,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          muted ? Icons.volume_off : Icons.volume_up,
          color: iconColor,
        ),
      ),
    );
  }
}

class _VideoStockPill extends StatelessWidget {
  const _VideoStockPill({required this.chip, required this.vui});

  final VideoStockChip chip;
  final MetricsVideoUiColors vui;

  @override
  Widget build(BuildContext context) {
    final positive = chip.changePercent >= 0;
    final label =
        '${positive ? '▲' : '▼'} ${positive ? '+' : ''}${chip.changePercent.toStringAsFixed(2)}%';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: vui.overlayCardBackground,
        borderRadius: MetricsRadius.fullAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MetricsSpacing.sm,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MetricsText(
              chip.symbol,
              variant: MetricsTextVariant.labelSmall,
              color: vui.onVideoPrimary,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(width: 4),
            MetricsText(
              label,
              variant: MetricsTextVariant.labelSmall,
              tone: positive ? MetricsTextTone.gain : MetricsTextTone.loss,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadStoryBar extends StatelessWidget {
  const _ReadStoryBar({
    required this.storyTitle,
    required this.onTap,
    required this.cardBackground,
    required this.textColor,
    required this.mutedColor,
  });

  final String storyTitle;
  final VoidCallback onTap;
  final Color cardBackground;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(MetricsRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(MetricsSpacing.sm),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.textLink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.article_outlined, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: MetricsSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetricsText(
                      'READ THE STORY',
                      variant: MetricsTextVariant.labelSmall,
                      color: mutedColor,
                      fontWeight: FontWeight.w600,
                    ),
                    MetricsText(
                      storyTitle,
                      variant: MetricsTextVariant.labelLarge,
                      color: textColor,
                      fontWeight: FontWeight.w700,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: textColor.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}