import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../app/providers.dart';
import '../domain/video.dart';

class VideoPipState {
  const VideoPipState({
    this.video,
    this.storyId,
    this.active = false,
    this.ready = false,
    this.playing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final NmtvVideo? video;
  final String? storyId;
  final bool active;
  final bool ready;
  final bool playing;
  final Duration position;
  final Duration duration;

  bool appliesToStory(String id) => active && storyId == id;

  VideoPipState copyWith({
    NmtvVideo? video,
    String? storyId,
    bool? active,
    bool? ready,
    bool? playing,
    Duration? position,
    Duration? duration,
  }) {
    return VideoPipState(
      video: video ?? this.video,
      storyId: storyId ?? this.storyId,
      active: active ?? this.active,
      ready: ready ?? this.ready,
      playing: playing ?? this.playing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

class VideoPipNotifier extends Notifier<VideoPipState> {
  VideoPlayerController? _controller;

  VideoPlayerController? get controller => _controller;

  @override
  VideoPipState build() => const VideoPipState();

  Future<String> _resolvePlaybackUrl(NmtvVideo video) async {
    var hls = video.hlsUrl;
    var mp4 = video.mp4Url;
    final mediaId = video.mediaId;
    if ((hls.isEmpty && mp4.isEmpty) &&
        mediaId != null &&
        mediaId.isNotEmpty) {
      try {
        final play = await ref.read(mediaApiProvider).fetchPlay(mediaId);
        if (play.url.isNotEmpty) {
          if (play.url.contains('.m3u8')) {
            hls = play.url;
          } else {
            mp4 = play.url;
          }
        }
      } catch (_) {}
    }
    final primary = kIsWeb ? mp4 : hls;
    final fallback = kIsWeb ? hls : mp4;
    if (primary.isNotEmpty) return primary;
    if (fallback.isNotEmpty) return fallback;
    return video.hlsUrl.isNotEmpty ? video.hlsUrl : video.mp4Url;
  }

  Future<VideoPlayerController> _open(NmtvVideo video) async {
    final resolved = await _resolvePlaybackUrl(video);
    final primaryUrl = resolved;
    final fallbackUrl =
        kIsWeb ? video.hlsUrl : (video.mp4Url.isNotEmpty ? video.mp4Url : resolved);
    VideoPlayerController? opened;
    try {
      opened = VideoPlayerController.networkUrl(Uri.parse(primaryUrl));
      await opened.initialize().timeout(const Duration(seconds: 8));
      return opened;
    } catch (_) {
      await opened?.dispose();
      final controller = VideoPlayerController.networkUrl(Uri.parse(fallbackUrl));
      await controller.initialize().timeout(const Duration(seconds: 8));
      return controller;
    }
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    state = state.copyWith(
      position: controller.value.position,
      duration: controller.value.duration,
      playing: controller.value.isPlaying,
    );
  }

  bool isHoldingVideo(String videoId) =>
      state.active && state.video?.id == videoId;

  Future<void> activate({
    required NmtvVideo video,
    required Duration position,
    bool play = true,
  }) async {
    await dismiss();
    state = VideoPipState(
      video: video,
      storyId: video.relatedStoryId,
      active: true,
      position: position,
      duration: Duration(seconds: video.durationSeconds),
    );

    try {
      final controller = await _open(video);
      _controller = controller;
      controller.addListener(_onTick);
      await controller.setLooping(true);
      final soundUnlocked = ref.read(videoPlaybackPrefsProvider).soundUnlocked;
      await controller.setVolume(soundUnlocked ? 1 : 0);
      await controller.seekTo(position);
      if (play) {
        await controller.play();
      }
      state = state.copyWith(
        ready: true,
        playing: play,
        duration: controller.value.duration,
        position: controller.value.position,
      );
    } catch (_) {
      await dismiss();
    }
  }

  Future<void> togglePlay() async {
    final controller = _controller;
    if (controller == null || !state.ready) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    state = state.copyWith(playing: controller.value.isPlaying);
  }

  Future<void> dismiss() async {
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onTick);
    if (controller != null) {
      await controller.dispose();
    }
    state = const VideoPipState();
  }
}

final videoPipProvider =
    NotifierProvider<VideoPipNotifier, VideoPipState>(VideoPipNotifier.new);