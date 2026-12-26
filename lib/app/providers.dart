import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../core/analytics/app_analytics.dart';
import '../core/storage/app_prefs.dart';
import '../core/widgets/reaction_row.dart';
import '../core/models/category.dart';
import '../features/auth/domain/auth_session.dart';
import '../features/news/data/mock_news_repository.dart';
import '../features/news/data/news_repository.dart';
import '../features/news/domain/story.dart';
import '../features/podcasts/data/mock_podcast_repository.dart';
import '../features/podcasts/data/podcast_repository.dart';
import '../features/podcasts/domain/podcast.dart';
import '../features/shell/data/config_repository.dart';
import '../features/shell/domain/app_config.dart';
import '../features/forum/data/forum_repository.dart';
import '../features/forum/data/mock_forum_repository.dart';
import '../features/forum/domain/forum.dart';
import '../features/videos/data/mock_video_repository.dart';
import '../features/videos/data/video_repository.dart';
import '../features/videos/domain/video.dart';

final prefsProvider = Provider<AppPrefs>((ref) {
  throw UnimplementedError('prefsProvider must be overridden in main()');
});

final newsRepositoryProvider = Provider<NewsRepository>(
  (ref) => MockNewsRepository(),
);

final podcastRepositoryProvider = Provider<PodcastRepository>(
  (ref) => MockPodcastRepository(),
);

final videoRepositoryProvider = Provider<VideoRepository>(
  (ref) => MockVideoRepository(),
);

final forumRepositoryProvider = Provider<ForumRepository>((ref) {
  ref.watch(authProvider);
  return MockForumRepository(ref.watch(prefsProvider));
});

final analyticsProvider = Provider<AppAnalytics>((ref) => AppAnalytics());

final configRepositoryProvider = Provider<ConfigRepository>(
  (ref) => MockConfigRepository(),
);

final videoFeedProvider = FutureProvider<List<NmtvVideo>>((ref) {
  return ref.watch(videoRepositoryProvider).fetchFeed();
});

final forumFollowingOnlyProvider =
    NotifierProvider<ForumFeedModeNotifier, bool>(ForumFeedModeNotifier.new);

class ForumFeedModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setFollowingOnly(bool value) => state = value;
}

final forumFeedProvider = FutureProvider<List<ForumPost>>((ref) {
  final engagement = ref.watch(forumEngagementProvider);
  return ref.watch(forumRepositoryProvider).fetchFeed(
        followingOnly: ref.watch(forumFollowingOnlyProvider),
        followedIds: engagement.followedIds,
        blockedIds: engagement.blockedIds,
      );
});

final forumPostProvider =
    FutureProvider.family<ForumPost, String>((ref, id) {
  return ref.watch(forumRepositoryProvider).fetchPost(id);
});

final forumRepliesProvider =
    FutureProvider.family<List<ForumPost>, String>((ref, id) {
  ref.watch(forumEngagementProvider);
  return ref.watch(forumRepositoryProvider).fetchReplies(id);
});

final forumUserProvider =
    FutureProvider.family<ForumUser, String>((ref, id) {
  return ref.watch(forumRepositoryProvider).fetchUser(id);
});

final forumUserPostsProvider =
    FutureProvider.family<List<ForumPost>, String>((ref, id) {
  return ref.watch(forumRepositoryProvider).fetchUserPosts(id);
});

final remoteConfigProvider = FutureProvider<AppRemoteConfig>((ref) {
  return ref.watch(configRepositoryProvider).fetch();
});

class AuthNotifier extends Notifier<AuthSession> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  AuthSession build() {
    final prefs = ref.watch(prefsProvider);
    return AuthSession(
      isSignedIn: prefs.isSignedIn,
      isGuest: prefs.isGuest,
      onboardingComplete: prefs.onboardingComplete,
      email: prefs.email,
      categories: prefs.categories,
    );
  }

  Future<void> continueAsGuest() async {
    await _prefs.setGuest(true);
    await _prefs.setSignedIn(false);
    await _prefs.setOnboardingComplete(true);
    state = state.copyWith(
      isGuest: true,
      isSignedIn: false,
      onboardingComplete: true,
    );
  }

  Future<void> signIn({required String email}) async {
    await _prefs.setEmail(email);
    await _prefs.setSignedIn(true);
    await _prefs.setGuest(false);
    state = state.copyWith(
      email: email,
      isSignedIn: true,
      isGuest: false,
    );
  }

  Future<void> saveCategories(List<String> categories) async {
    await _prefs.setCategories(categories);
    await _prefs.setOnboardingComplete(true);
    state = state.copyWith(
      categories: categories,
      onboardingComplete: true,
    );
  }

  Future<void> signOut() async {
    await _prefs.setSignedIn(false);
    await _prefs.setGuest(true);
    await _prefs.setEmail(null);
    state = state.copyWith(
      isSignedIn: false,
      isGuest: true,
      clearEmail: true,
    );
  }

  Future<void> deleteAccount() async {
    await _prefs.clearAccount();
    await _prefs.setOnboardingComplete(false);
    state = const AuthSession(
      isSignedIn: false,
      isGuest: true,
      onboardingComplete: false,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthSession>(AuthNotifier.new);

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.textScale,
    required this.snapMode,
    required this.notifyBreaking,
    required this.notifyMorning,
    required this.notifyPodcast,
    required this.dataSaver,
  });

  final ThemeMode themeMode;
  final double textScale;
  final String snapMode;
  final bool notifyBreaking;
  final bool notifyMorning;
  final bool notifyPodcast;
  final bool dataSaver;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? textScale,
    String? snapMode,
    bool? notifyBreaking,
    bool? notifyMorning,
    bool? notifyPodcast,
    bool? dataSaver,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      snapMode: snapMode ?? this.snapMode,
      notifyBreaking: notifyBreaking ?? this.notifyBreaking,
      notifyMorning: notifyMorning ?? this.notifyMorning,
      notifyPodcast: notifyPodcast ?? this.notifyPodcast,
      dataSaver: dataSaver ?? this.dataSaver,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  SettingsState build() {
    final prefs = ref.watch(prefsProvider);
    return SettingsState(
      themeMode: switch (prefs.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      textScale: prefs.textScale,
      snapMode: prefs.snapMode,
      notifyBreaking: prefs.notifyBreaking,
      notifyMorning: prefs.notifyMorning,
      notifyPodcast: prefs.notifyPodcast,
      dataSaver: prefs.dataSaver,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setThemeMode(value);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setTextScale(double value) async {
    await _prefs.setTextScale(value);
    state = state.copyWith(textScale: value);
  }

  Future<void> setSnapMode(String value) async {
    await _prefs.setSnapMode(value);
    state = state.copyWith(snapMode: value);
  }

  Future<void> setNotifyBreaking(bool value) async {
    await _prefs.setNotifyBreaking(value);
    state = state.copyWith(notifyBreaking: value);
  }

  Future<void> setNotifyMorning(bool value) async {
    await _prefs.setNotifyMorning(value);
    state = state.copyWith(notifyMorning: value);
  }

  Future<void> setNotifyPodcast(bool value) async {
    await _prefs.setNotifyPodcast(value);
    state = state.copyWith(notifyPodcast: value);
  }

  Future<void> setDataSaver(bool value) async {
    await _prefs.setDataSaver(value);
    state = state.copyWith(dataSaver: value);
    ref.read(analyticsProvider).track(
          'data_saver_toggled',
          tab: 'settings',
          properties: {'enabled': value},
        );
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

class EngagementNotifier extends Notifier<StoryEngagement> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  StoryEngagement build() {
    ref.watch(authProvider);
    final prefs = ref.watch(prefsProvider);
    final raw = prefs.reactionsJson;
    final reactions = <String, StoryReaction>{};
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        reactions[entry.key] = StoryReaction.values.firstWhere(
          (value) => value.name == entry.value,
          orElse: () => StoryReaction.up,
        );
      }
    }
    return StoryEngagement(
      savedIds: prefs.savedStoryIds.toSet(),
      reactions: reactions,
    );
  }

  Future<bool> toggleSave(String storyId) async {
    final auth = ref.read(authProvider);
    if (!auth.isSignedIn) return false;
    final next = {...state.savedIds};
    if (!next.add(storyId)) {
      next.remove(storyId);
    }
    await _prefs.setSavedStoryIds(next.toList());
    state = state.copyWith(savedIds: next);
    return true;
  }

  Future<void> react(String storyId, StoryReaction reaction) async {
    final next = {...state.reactions, storyId: reaction};
    await _prefs.setReactionsJson(
      jsonEncode(next.map((key, value) => MapEntry(key, value.name))),
    );
    state = state.copyWith(reactions: next);
  }

  Future<void> toggleLike(String storyId) async {
    final next = {...state.reactions};
    if (next[storyId] == StoryReaction.up) {
      next.remove(storyId);
    } else {
      next[storyId] = StoryReaction.up;
    }
    await _prefs.setReactionsJson(
      jsonEncode(next.map((key, value) => MapEntry(key, value.name))),
    );
    state = state.copyWith(reactions: next);
  }
}

final engagementProvider =
    NotifierProvider<EngagementNotifier, StoryEngagement>(EngagementNotifier.new);

class VideoEngagement {
  const VideoEngagement({
    required this.savedIds,
    required this.likedIds,
  });

  final Set<String> savedIds;
  final Set<String> likedIds;

  VideoEngagement copyWith({
    Set<String>? savedIds,
    Set<String>? likedIds,
  }) {
    return VideoEngagement(
      savedIds: savedIds ?? this.savedIds,
      likedIds: likedIds ?? this.likedIds,
    );
  }
}

class VideoEngagementNotifier extends Notifier<VideoEngagement> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  VideoEngagement build() {
    ref.watch(authProvider);
    final prefs = ref.watch(prefsProvider);
    return VideoEngagement(
      savedIds: prefs.savedVideoIds.toSet(),
      likedIds: prefs.likedVideoIds.toSet(),
    );
  }

  Future<bool> toggleSave(String videoId) async {
    if (!ref.read(authProvider).isSignedIn) return false;
    final next = {...state.savedIds};
    if (!next.add(videoId)) {
      next.remove(videoId);
    }
    await _prefs.setSavedVideoIds(next.toList());
    state = state.copyWith(savedIds: next);
    ref.read(analyticsProvider).track(
          next.contains(videoId) ? 'video_save' : 'video_unsave',
          tab: 'videos',
          properties: {'video_id': videoId},
        );
    return true;
  }

  Future<void> toggleLike(String videoId) async {
    final next = {...state.likedIds};
    if (!next.add(videoId)) {
      next.remove(videoId);
    }
    await _prefs.setLikedVideoIds(next.toList());
    state = state.copyWith(likedIds: next);
    ref.read(analyticsProvider).track(
          'video_reaction',
          tab: 'videos',
          properties: {'video_id': videoId, 'liked': next.contains(videoId)},
        );
  }
}

final videoEngagementProvider =
    NotifierProvider<VideoEngagementNotifier, VideoEngagement>(
  VideoEngagementNotifier.new,
);

class VideoPlaybackPrefs {
  const VideoPlaybackPrefs({
    required this.soundUnlocked,
    required this.captionsEnabled,
  });

  final bool soundUnlocked;
  final bool captionsEnabled;

  VideoPlaybackPrefs copyWith({
    bool? soundUnlocked,
    bool? captionsEnabled,
  }) {
    return VideoPlaybackPrefs(
      soundUnlocked: soundUnlocked ?? this.soundUnlocked,
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
    );
  }
}

class VideoPlaybackPrefsNotifier extends Notifier<VideoPlaybackPrefs> {
  @override
  VideoPlaybackPrefs build() {
    final prefs = ref.watch(prefsProvider);
    return VideoPlaybackPrefs(
      soundUnlocked: prefs.videoSoundUnlocked,
      captionsEnabled: prefs.videoCaptionsEnabled,
    );
  }

  Future<void> unlockSound() async {
    await ref.read(prefsProvider).setVideoSoundUnlocked(true);
    state = state.copyWith(soundUnlocked: true);
  }

  Future<void> setCaptionsEnabled(bool value) async {
    await ref.read(prefsProvider).setVideoCaptionsEnabled(value);
    state = state.copyWith(captionsEnabled: value);
  }
}

final videoPlaybackPrefsProvider =
    NotifierProvider<VideoPlaybackPrefsNotifier, VideoPlaybackPrefs>(
  VideoPlaybackPrefsNotifier.new,
);

class PersonalizedFeedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setPersonalized(bool value) => state = value;
}

final personalizedFeedProvider =
    NotifierProvider<PersonalizedFeedNotifier, bool>(
  PersonalizedFeedNotifier.new,
);

final top10Provider = FutureProvider<List<Story>>((ref) async {
  final auth = ref.watch(authProvider);
  final personalized = ref.watch(personalizedFeedProvider);
  return ref.watch(newsRepositoryProvider).fetchTop10(
        personalized: personalized && auth.isSignedIn && auth.hasCategories,
        categories: auth.categories,
      );
});

final bannerProvider = FutureProvider<BreakingBanner?>((ref) {
  return ref.watch(newsRepositoryProvider).fetchBanner();
});

final bannerDismissedProvider =
    NotifierProvider<BannerDismissedNotifier, bool>(BannerDismissedNotifier.new);

class BannerDismissedNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(prefsProvider).bannerDismissed;

  Future<void> dismiss() async {
    await ref.read(prefsProvider).setBannerDismissed(true);
    state = true;
  }
}

class NewsCategoryFilter {
  const NewsCategoryFilter.all() : category = null;
  const NewsCategoryFilter.only(this.category);

  final NewsCategory? category;
}

class AllNewsCategoryNotifier extends Notifier<NewsCategoryFilter> {
  @override
  NewsCategoryFilter build() => const NewsCategoryFilter.all();

  void setFilter(NewsCategoryFilter filter) => state = filter;
}

final allNewsCategoryProvider =
    NotifierProvider<AllNewsCategoryNotifier, NewsCategoryFilter>(
  AllNewsCategoryNotifier.new,
);

final showsProvider = FutureProvider<List<PodcastShow>>((ref) {
  return ref.watch(podcastRepositoryProvider).fetchShows();
});

class FollowedShowsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(authProvider);
    return ref.watch(prefsProvider).followedShowIds.toSet();
  }

  Future<bool> toggle(String showId) async {
    if (!ref.read(authProvider).isSignedIn) return false;
    final next = {...state};
    if (!next.add(showId)) next.remove(showId);
    await ref.read(prefsProvider).setFollowedShowIds(next.toList());
    state = next;
    return true;
  }
}

final followedShowsProvider =
    NotifierProvider<FollowedShowsNotifier, Set<String>>(
  FollowedShowsNotifier.new,
);

class PlayerState {
  const PlayerState({
    this.episode,
    this.show,
    this.playing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1,
  });

  final PodcastEpisode? episode;
  final PodcastShow? show;
  final bool playing;
  final Duration position;
  final Duration duration;
  final double speed;

  bool get hasEpisode => episode != null;

  PlayerState copyWith({
    PodcastEpisode? episode,
    PodcastShow? show,
    bool? playing,
    Duration? position,
    Duration? duration,
    double? speed,
    bool clear = false,
  }) {
    if (clear) return const PlayerState();
    return PlayerState(
      episode: episode ?? this.episode,
      show: show ?? this.show,
      playing: playing ?? this.playing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerState> {
  late final AudioPlayer _player;

  @override
  PlayerState build() {
    _player = AudioPlayer();
    ref.onDispose(_player.dispose);

    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(playing: playerState.playing);
    });
    _player.positionStream.listen((position) {
      state = state.copyWith(position: position);
      final episode = state.episode;
      if (episode != null) {
        ref.read(prefsProvider).setListenPosition(episode.id, position.inSeconds);
      }
    });
    _player.durationStream.listen((duration) {
      if (duration != null) {
        state = state.copyWith(duration: duration);
      }
    });

    return const PlayerState();
  }

  Future<void> playEpisode(PodcastEpisode episode, PodcastShow show) async {
    final resumeAt = ref.read(prefsProvider).listenPosition(episode.id);
    state = state.copyWith(
      episode: episode,
      show: show,
      duration: Duration(seconds: episode.durationSeconds),
    );
    try {
      await _player.setUrl(episode.audioUrl);
      if (resumeAt > 0) {
        await _player.seek(Duration(seconds: resumeAt));
      }
      await _player.play();
    } catch (_) {
      // Keep UI state even if the demo audio URL cannot load.
      state = state.copyWith(playing: true);
    }
  }

  Future<void> toggle() async {
    if (state.playing) {
      await _player.pause();
      state = state.copyWith(playing: false);
    } else {
      await _player.play();
      state = state.copyWith(playing: true);
    }
  }

  Future<void> pauseForVideo() async {
    if (!state.playing) return;
    await _player.pause();
    state = state.copyWith(playing: false);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
    state = state.copyWith(position: position);
  }

  Future<void> skip(int seconds) async {
    final next = state.position + Duration(seconds: seconds);
    final clamped = next < Duration.zero
        ? Duration.zero
        : (state.duration > Duration.zero && next > state.duration
            ? state.duration
            : next);
    await seek(clamped);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }
}

final playerProvider =
    NotifierProvider<PlayerNotifier, PlayerState>(PlayerNotifier.new);

class ForumEngagement {
  const ForumEngagement({
    required this.likedIds,
    required this.repostedIds,
    required this.followedIds,
    required this.blockedIds,
    required this.reportedIds,
    required this.guidelinesAccepted,
  });

  final Set<String> likedIds;
  final Set<String> repostedIds;
  final Set<String> followedIds;
  final Set<String> blockedIds;
  final Set<String> reportedIds;
  final bool guidelinesAccepted;

  ForumEngagement copyWith({
    Set<String>? likedIds,
    Set<String>? repostedIds,
    Set<String>? followedIds,
    Set<String>? blockedIds,
    Set<String>? reportedIds,
    bool? guidelinesAccepted,
  }) {
    return ForumEngagement(
      likedIds: likedIds ?? this.likedIds,
      repostedIds: repostedIds ?? this.repostedIds,
      followedIds: followedIds ?? this.followedIds,
      blockedIds: blockedIds ?? this.blockedIds,
      reportedIds: reportedIds ?? this.reportedIds,
      guidelinesAccepted: guidelinesAccepted ?? this.guidelinesAccepted,
    );
  }
}

class ForumEngagementNotifier extends Notifier<ForumEngagement> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  ForumEngagement build() {
    ref.watch(authProvider);
    final prefs = ref.watch(prefsProvider);
    return ForumEngagement(
      likedIds: prefs.forumLikedPostIds.toSet(),
      repostedIds: prefs.forumRepostedPostIds.toSet(),
      followedIds: prefs.forumFollowedUserIds.toSet(),
      blockedIds: prefs.forumBlockedUserIds.toSet(),
      reportedIds: prefs.forumReportedPostIds.toSet(),
      guidelinesAccepted: prefs.forumGuidelinesAccepted,
    );
  }

  bool get _signedIn => ref.read(authProvider).isSignedIn;

  Future<bool> toggleLike(String postId) async {
    if (!_signedIn) return false;
    final next = {...state.likedIds};
    if (!next.add(postId)) next.remove(postId);
    await _prefs.setForumLikedPostIds(next.toList());
    state = state.copyWith(likedIds: next);
    ref.read(analyticsProvider).track(
          'forum_like',
          tab: 'forum',
          properties: {'post_id': postId, 'liked': next.contains(postId)},
        );
    return true;
  }

  Future<bool> toggleRepost(String postId) async {
    if (!_signedIn) return false;
    final next = {...state.repostedIds};
    if (!next.add(postId)) next.remove(postId);
    await _prefs.setForumRepostedPostIds(next.toList());
    state = state.copyWith(repostedIds: next);
    ref.read(analyticsProvider).track(
          'forum_repost',
          tab: 'forum',
          properties: {'post_id': postId, 'reposted': next.contains(postId)},
        );
    return true;
  }

  Future<bool> toggleFollow(String userId) async {
    if (!_signedIn) return false;
    final next = {...state.followedIds};
    if (!next.add(userId)) next.remove(userId);
    await _prefs.setForumFollowedUserIds(next.toList());
    state = state.copyWith(followedIds: next);
    ref.read(analyticsProvider).track(
          'forum_follow',
          tab: 'forum',
          properties: {'user_id': userId, 'followed': next.contains(userId)},
        );
    ref.invalidate(forumFeedProvider);
    return true;
  }

  Future<bool> blockUser(String userId) async {
    if (!_signedIn) return false;
    final next = {...state.blockedIds, userId};
    await _prefs.setForumBlockedUserIds(next.toList());
    state = state.copyWith(blockedIds: next);
    ref.read(analyticsProvider).track(
          'forum_block',
          tab: 'forum',
          properties: {'user_id': userId},
        );
    ref.invalidate(forumFeedProvider);
    return true;
  }

  Future<bool> reportPost(String postId) async {
    if (!_signedIn) return false;
    final next = {...state.reportedIds, postId};
    await _prefs.setForumReportedPostIds(next.toList());
    state = state.copyWith(reportedIds: next);
    ref.read(analyticsProvider).track(
          'forum_report',
          tab: 'forum',
          properties: {'post_id': postId},
        );
    return true;
  }

  Future<void> acceptGuidelines() async {
    await _prefs.setForumGuidelinesAccepted(true);
    state = state.copyWith(guidelinesAccepted: true);
  }
}

final forumEngagementProvider =
    NotifierProvider<ForumEngagementNotifier, ForumEngagement>(
  ForumEngagementNotifier.new,
);
