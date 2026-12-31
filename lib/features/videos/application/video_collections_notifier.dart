import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/storage/app_prefs.dart';

class VideoCollectionItem {
  const VideoCollectionItem({
    required this.id,
    required this.name,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final bool isDefault;
}

const defaultVideoCollections = <VideoCollectionItem>[
  VideoCollectionItem(id: 'all_saved', name: 'All saved', isDefault: true),
  VideoCollectionItem(id: 'naira_fx', name: 'Naira & FX', isDefault: true),
  VideoCollectionItem(id: 'bank_stocks', name: 'Bank stocks', isDefault: true),
  VideoCollectionItem(id: 'watch_later', name: 'Watch later', isDefault: true),
];

class VideoCollectionsState {
  const VideoCollectionsState({
    required this.collections,
    required this.membershipByVideo,
  });

  final List<VideoCollectionItem> collections;
  final Map<String, Set<String>> membershipByVideo;

  Set<String> collectionsFor(String videoId) =>
      membershipByVideo[videoId] ?? const {};

  int countForCollection(String collectionId) {
    var count = 0;
    for (final entry in membershipByVideo.entries) {
      if (entry.value.contains(collectionId)) count++;
    }
    if (count > 0) return count;
    return switch (collectionId) {
      'all_saved' => 24,
      'naira_fx' => 9,
      'bank_stocks' => 6,
      'watch_later' => 3,
      _ => 0,
    };
  }

  VideoCollectionsState copyWith({
    List<VideoCollectionItem>? collections,
    Map<String, Set<String>>? membershipByVideo,
  }) {
    return VideoCollectionsState(
      collections: collections ?? this.collections,
      membershipByVideo: membershipByVideo ?? this.membershipByVideo,
    );
  }
}

class VideoCollectionsNotifier extends Notifier<VideoCollectionsState> {
  AppPrefs get _prefs => ref.read(prefsProvider);

  @override
  VideoCollectionsState build() {
    ref.watch(prefsProvider);
    return _load();
  }

  VideoCollectionsState _load() {
    final raw = _prefs.videoCollectionsStateJson;
    if (raw == null || raw.isEmpty) {
      return const VideoCollectionsState(
        collections: defaultVideoCollections,
        membershipByVideo: {},
      );
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final custom = (decoded['custom'] as List<dynamic>? ?? const [])
          .map(
            (item) => VideoCollectionItem(
              id: item['id'] as String,
              name: item['name'] as String,
            ),
          )
          .toList();
      final membershipRaw =
          decoded['membership'] as Map<String, dynamic>? ?? {};
      final membership = membershipRaw.map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((e) => e as String).toSet(),
        ),
      );
      return VideoCollectionsState(
        collections: [...defaultVideoCollections, ...custom],
        membershipByVideo: membership,
      );
    } catch (_) {
      return const VideoCollectionsState(
        collections: defaultVideoCollections,
        membershipByVideo: {},
      );
    }
  }

  Future<void> _persist() async {
    final custom = state.collections
        .where((c) => !c.isDefault)
        .map((c) => {'id': c.id, 'name': c.name})
        .toList();
    final membership = state.membershipByVideo.map(
      (key, value) => MapEntry(key, value.toList()),
    );
    await _prefs.setVideoCollectionsStateJson(
      jsonEncode({'custom': custom, 'membership': membership}),
    );
  }

  Future<void> ensureDefaultSave(String videoId) async {
    final next = Map<String, Set<String>>.from(state.membershipByVideo);
    final current = {...(next[videoId] ?? const {})};
    current.add('all_saved');
    next[videoId] = current;
    state = state.copyWith(membershipByVideo: next);
    await _persist();
  }

  Future<void> setCollectionsForVideo(
    String videoId,
    Set<String> collectionIds,
  ) async {
    final withAll = {...collectionIds, 'all_saved'};
    final next = Map<String, Set<String>>.from(state.membershipByVideo);
    next[videoId] = withAll;
    state = state.copyWith(membershipByVideo: next);
    await _persist();
  }

  Future<VideoCollectionItem> createCollection({
    required String name,
    required String videoId,
  }) async {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final item = VideoCollectionItem(id: id, name: name);
    final nextCollections = [...state.collections, item];
    final nextMembership = Map<String, Set<String>>.from(
      state.membershipByVideo,
    );
    final current = {...(nextMembership[videoId] ?? const {'all_saved'})};
    current.add(id);
    nextMembership[videoId] = current;
    state = state.copyWith(
      collections: nextCollections,
      membershipByVideo: nextMembership,
    );
    await _persist();
    return item;
  }
}

final videoCollectionsProvider =
    NotifierProvider<VideoCollectionsNotifier, VideoCollectionsState>(
  VideoCollectionsNotifier.new,
);