import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingKey = 'onboarding_complete';
  static const _guestKey = 'is_guest';
  static const _signedInKey = 'is_signed_in';
  static const _emailKey = 'user_email';
  static const _categoriesKey = 'categories';
  static const _savedStoriesKey = 'saved_stories';
  static const _savedStoriesAtKey = 'saved_stories_saved_at';
  static const _savedVideosKey = 'saved_videos';
  static const _likedVideosKey = 'liked_videos';
  static const _reactionsKey = 'story_reactions';
  static const _themeKey = 'theme_mode';
  static const _textScaleKey = 'text_scale';
  static const _snapModeKey = 'snap_mode';
  static const _notifyBreakingKey = 'notify_breaking';
  static const _notifyMorningKey = 'notify_morning';
  static const _notifyPodcastKey = 'notify_podcast';
  static const _notifyVideosKey = 'notify_videos';
  static const _notifyNewPodcastsKey = 'notify_new_podcasts';
  static const _notifyCategoriesKey = 'notify_categories';
  static const _quietHoursKey = 'quiet_hours_enabled';
  static const _quietStartKey = 'quiet_hours_start';
  static const _quietEndKey = 'quiet_hours_end';
  static const _followedShowsKey = 'followed_shows';
  static const _listenPrefix = 'listen_position_';
  static const _bannerDismissedKey = 'banner_dismissed';
  static const _dataSaverKey = 'data_saver';
  static const _videoSoundUnlockedKey = 'video_sound_unlocked';
  static const _videoCaptionsKey = 'video_captions';
  static const _videoCollectionsStateKey = 'video_collection_state_v1';
  static const _forumLikedKey = 'forum_liked_posts';
  static const _forumRepostedKey = 'forum_reposted_posts';
  static const _forumFollowedKey = 'forum_followed_users';
  static const _forumBlockedKey = 'forum_blocked_users';
  static const _forumReportedKey = 'forum_reported_posts';
  static const _forumGuidelinesKey = 'forum_guidelines_accepted';
  static const _forumLocalPostsKey = 'forum_local_posts';
  static const _deviceIdKey = 'install_device_id';
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _mockContentKey = 'mock_content_enabled';
  static const _chuckerInspectorKey = 'chucker_inspector_enabled';

  String get deviceId {
    final existing = _prefs.getString(_deviceIdKey);
    if (existing != null && existing.length >= 16) return existing;
    final generated = _newInstallId();
    _prefs.setString(_deviceIdKey, generated);
    return generated;
  }

  String _newInstallId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  String? get accessToken => _prefs.getString(_accessTokenKey);
  Future<void> setAccessToken(String value) =>
      _prefs.setString(_accessTokenKey, value);

  String? get refreshToken => _prefs.getString(_refreshTokenKey);
  Future<void> setRefreshToken(String value) =>
      _prefs.setString(_refreshTokenKey, value);

  bool get mockContentEnabled => _prefs.getBool(_mockContentKey) ?? true;
  Future<void> setMockContentEnabled(bool value) =>
      _prefs.setBool(_mockContentKey, value);

  /// Chucker HTTP inspector (debug-oriented; default on).
  bool get chuckerInspectorEnabled =>
      _prefs.getBool(_chuckerInspectorKey) ?? true;
  Future<void> setChuckerInspectorEnabled(bool value) =>
      _prefs.setBool(_chuckerInspectorKey, value);

  Future<void> clearTokens() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  bool get onboardingComplete => _prefs.getBool(_onboardingKey) ?? false;
  Future<void> setOnboardingComplete(bool value) =>
      _prefs.setBool(_onboardingKey, value);

  bool get isGuest => _prefs.getBool(_guestKey) ?? true;
  Future<void> setGuest(bool value) => _prefs.setBool(_guestKey, value);

  bool get isSignedIn => _prefs.getBool(_signedInKey) ?? false;
  Future<void> setSignedIn(bool value) => _prefs.setBool(_signedInKey, value);

  String? get email => _prefs.getString(_emailKey);
  Future<void> setEmail(String? value) async {
    if (value == null) {
      await _prefs.remove(_emailKey);
    } else {
      await _prefs.setString(_emailKey, value);
    }
  }

  List<String> get categories => _prefs.getStringList(_categoriesKey) ?? const [];
  Future<void> setCategories(List<String> value) =>
      _prefs.setStringList(_categoriesKey, value);

  List<String> get savedStoryIds =>
      _prefs.getStringList(_savedStoriesKey) ?? const [];
  Future<void> setSavedStoryIds(List<String> value) =>
      _prefs.setStringList(_savedStoriesKey, value);

  Map<String, int> get savedStorySavedAtEpochMs {
    final raw = _prefs.getString(_savedStoriesAtKey);
    if (raw == null || raw.isEmpty) return const {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, (value as num).toInt()),
    );
  }

  Future<void> setSavedStorySavedAtEpochMs(Map<String, int> value) =>
      _prefs.setString(_savedStoriesAtKey, jsonEncode(value));

  List<String> get savedVideoIds =>
      _prefs.getStringList(_savedVideosKey) ?? const [];
  Future<void> setSavedVideoIds(List<String> value) =>
      _prefs.setStringList(_savedVideosKey, value);

  List<String> get likedVideoIds =>
      _prefs.getStringList(_likedVideosKey) ?? const [];
  Future<void> setLikedVideoIds(List<String> value) =>
      _prefs.setStringList(_likedVideosKey, value);

  String? get reactionsJson => _prefs.getString(_reactionsKey);
  Future<void> setReactionsJson(String value) =>
      _prefs.setString(_reactionsKey, value);

  String get themeMode => _prefs.getString(_themeKey) ?? 'system';
  Future<void> setThemeMode(String value) => _prefs.setString(_themeKey, value);

  double get textScale => _prefs.getDouble(_textScaleKey) ?? 1;
  Future<void> setTextScale(double value) =>
      _prefs.setDouble(_textScaleKey, value);

  String get snapMode => _prefs.getString(_snapModeKey) ?? 'gentle';
  Future<void> setSnapMode(String value) => _prefs.setString(_snapModeKey, value);

  bool get notifyBreaking => _prefs.getBool(_notifyBreakingKey) ?? true;
  Future<void> setNotifyBreaking(bool value) =>
      _prefs.setBool(_notifyBreakingKey, value);

  bool get notifyMorning => _prefs.getBool(_notifyMorningKey) ?? true;
  Future<void> setNotifyMorning(bool value) =>
      _prefs.setBool(_notifyMorningKey, value);

  bool get notifyPodcast => _prefs.getBool(_notifyPodcastKey) ?? true;
  Future<void> setNotifyPodcast(bool value) =>
      _prefs.setBool(_notifyPodcastKey, value);

  bool get notifyVideos => _prefs.getBool(_notifyVideosKey) ?? true;
  Future<void> setNotifyVideos(bool value) =>
      _prefs.setBool(_notifyVideosKey, value);

  bool get notifyNewPodcasts => _prefs.getBool(_notifyNewPodcastsKey) ?? true;
  Future<void> setNotifyNewPodcasts(bool value) =>
      _prefs.setBool(_notifyNewPodcastsKey, value);

  bool get notifyCategories => _prefs.getBool(_notifyCategoriesKey) ?? true;
  Future<void> setNotifyCategories(bool value) =>
      _prefs.setBool(_notifyCategoriesKey, value);

  bool get quietHoursEnabled => _prefs.getBool(_quietHoursKey) ?? true;
  Future<void> setQuietHoursEnabled(bool value) =>
      _prefs.setBool(_quietHoursKey, value);

  /// Minutes from midnight (0–1439).
  int get quietHoursStartMinutes => _prefs.getInt(_quietStartKey) ?? 22 * 60;
  Future<void> setQuietHoursStartMinutes(int value) =>
      _prefs.setInt(_quietStartKey, value);

  int get quietHoursEndMinutes => _prefs.getInt(_quietEndKey) ?? 7 * 60;
  Future<void> setQuietHoursEndMinutes(int value) =>
      _prefs.setInt(_quietEndKey, value);

  List<String> get followedShowIds =>
      _prefs.getStringList(_followedShowsKey) ?? const [];
  Future<void> setFollowedShowIds(List<String> value) =>
      _prefs.setStringList(_followedShowsKey, value);

  int listenPosition(String episodeId) =>
      _prefs.getInt('$_listenPrefix$episodeId') ?? 0;
  Future<void> setListenPosition(String episodeId, int seconds) =>
      _prefs.setInt('$_listenPrefix$episodeId', seconds);

  bool get bannerDismissed => _prefs.getBool(_bannerDismissedKey) ?? false;
  Future<void> setBannerDismissed(bool value) =>
      _prefs.setBool(_bannerDismissedKey, value);

  bool get dataSaver => _prefs.getBool(_dataSaverKey) ?? false;
  Future<void> setDataSaver(bool value) => _prefs.setBool(_dataSaverKey, value);

  bool get videoSoundUnlocked => _prefs.getBool(_videoSoundUnlockedKey) ?? false;
  Future<void> setVideoSoundUnlocked(bool value) =>
      _prefs.setBool(_videoSoundUnlockedKey, value);

  bool get videoCaptionsEnabled => _prefs.getBool(_videoCaptionsKey) ?? true;
  Future<void> setVideoCaptionsEnabled(bool value) =>
      _prefs.setBool(_videoCaptionsKey, value);

  String? get videoCollectionsStateJson =>
      _prefs.getString(_videoCollectionsStateKey);
  Future<void> setVideoCollectionsStateJson(String value) =>
      _prefs.setString(_videoCollectionsStateKey, value);

  List<String> get forumLikedPostIds =>
      _prefs.getStringList(_forumLikedKey) ?? const [];
  Future<void> setForumLikedPostIds(List<String> value) =>
      _prefs.setStringList(_forumLikedKey, value);

  List<String> get forumRepostedPostIds =>
      _prefs.getStringList(_forumRepostedKey) ?? const [];
  Future<void> setForumRepostedPostIds(List<String> value) =>
      _prefs.setStringList(_forumRepostedKey, value);

  List<String> get forumFollowedUserIds =>
      _prefs.getStringList(_forumFollowedKey) ?? const [];
  Future<void> setForumFollowedUserIds(List<String> value) =>
      _prefs.setStringList(_forumFollowedKey, value);

  List<String> get forumBlockedUserIds =>
      _prefs.getStringList(_forumBlockedKey) ?? const [];
  Future<void> setForumBlockedUserIds(List<String> value) =>
      _prefs.setStringList(_forumBlockedKey, value);

  List<String> get forumReportedPostIds =>
      _prefs.getStringList(_forumReportedKey) ?? const [];
  Future<void> setForumReportedPostIds(List<String> value) =>
      _prefs.setStringList(_forumReportedKey, value);

  bool get forumGuidelinesAccepted =>
      _prefs.getBool(_forumGuidelinesKey) ?? false;
  Future<void> setForumGuidelinesAccepted(bool value) =>
      _prefs.setBool(_forumGuidelinesKey, value);

  List<String> get localForumPostsJson =>
      _prefs.getStringList(_forumLocalPostsKey) ?? const [];
  Future<void> setLocalForumPostsJson(List<String> value) =>
      _prefs.setStringList(_forumLocalPostsKey, value);

  Future<void> clearAccount() async {
    await clearTokens();
    await setSignedIn(false);
    await setGuest(true);
    await setEmail(null);
    await setSavedStoryIds(const []);
    await setSavedStorySavedAtEpochMs(const {});
    await setSavedVideoIds(const []);
    await setLikedVideoIds(const []);
    await _prefs.remove(_videoCollectionsStateKey);
    await setForumLikedPostIds(const []);
    await setForumRepostedPostIds(const []);
    await setForumFollowedUserIds(const []);
    await setForumBlockedUserIds(const []);
    await setForumReportedPostIds(const []);
    await setForumGuidelinesAccepted(false);
    await setLocalForumPostsJson(const []);
    await setFollowedShowIds(const []);
    await setCategories(const []);
    await setReactionsJson('{}');
    for (final key in _prefs.getKeys()) {
      if (key.startsWith(_listenPrefix)) {
        await _prefs.remove(key);
      }
    }
  }
}
