import 'dart:convert';

import '../../../core/storage/app_prefs.dart';
import '../domain/forum.dart';
import 'forum_repository.dart';
import 'mock_forum_data.dart';

class MockForumRepository implements ForumRepository {
  MockForumRepository(this._prefs) {
    _posts.addAll(mockForumPosts);
    for (final raw in _prefs.localForumPostsJson) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _posts.add(ForumPost.fromJson(decoded.cast<String, Object?>()));
      }
    }
    for (final post in _posts) {
      if (!post.id.startsWith('local-')) continue;
      final n = int.tryParse(post.id.substring(6));
      if (n != null && n >= _nextId) _nextId = n + 1;
    }
  }

  final AppPrefs _prefs;
  final List<ForumPost> _posts = [];
  var _nextId = 100;

  @override
  Future<List<ForumPost>> fetchFeed({
    required bool followingOnly,
    required Set<String> followedIds,
    required Set<String> blockedIds,
    required Set<String> hiddenPostIds,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final feed = _posts.where((post) {
      if (post.isReply) return false;
      if (hiddenPostIds.contains(post.id)) return false;
      if (blockedIds.contains(post.authorId)) return false;
      if (followingOnly &&
          post.authorId != currentForumUserId &&
          !followedIds.contains(post.authorId)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return feed;
  }

  @override
  Future<ForumPost> fetchPost(String id) async {
    return _posts.firstWhere((post) => post.id == id);
  }

  @override
  Future<List<ForumPost>> fetchReplies(String postId) async {
    final replies = _posts.where((post) => post.replyToId == postId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return replies;
  }

  @override
  Future<ForumUser> fetchUser(String id) async {
    return mockForumUsers.firstWhere((user) => user.id == id);
  }

  @override
  Future<List<ForumPost>> fetchUserPosts(String userId) async {
    final posts = _posts
        .where((post) => post.authorId == userId && !post.isReply)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  @override
  Future<List<ForumPost>> fetchUserReplies(String userId) async {
    final replies = _posts
        .where((post) => post.authorId == userId && post.isReply)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return replies;
  }

  @override
  Future<ForumPost> createPost({
    required String authorId,
    required String body,
    String? quotedPostId,
    String? storyId,
  }) async {
    final post = ForumPost(
      id: 'local-${_nextId++}',
      authorId: authorId,
      body: body,
      createdAt: DateTime.now(),
      likeCount: 0,
      replyCount: 0,
      repostCount: 0,
      quotedPostId: quotedPostId,
      storyId: storyId,
    );
    _posts.insert(0, post);
    await _persistLocal();
    return post;
  }

  String _threadRootId(String postId) {
    var id = postId;
    for (var guard = 0; guard < 32; guard++) {
      final post = _posts.firstWhere((item) => item.id == id);
      if (post.replyToId == null) return id;
      id = post.replyToId!;
    }
    return postId;
  }

  void _incrementReplyCount(String postId) {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index < 0) return;
    _posts[index] = _posts[index].copyWith(
      replyCount: _posts[index].replyCount + 1,
    );
  }

  @override
  Future<ForumPost> createReply({
    required String authorId,
    required String postId,
    required String body,
  }) async {
    final reply = ForumPost(
      id: 'local-${_nextId++}',
      authorId: authorId,
      body: body,
      createdAt: DateTime.now(),
      likeCount: 0,
      replyCount: 0,
      repostCount: 0,
      replyToId: postId,
    );
    _posts.add(reply);
    _incrementReplyCount(postId);
    final rootId = _threadRootId(postId);
    if (rootId != postId) {
      _incrementReplyCount(rootId);
    }
    await _persistLocal();
    return reply;
  }

  Future<void> _persistLocal() async {
    final local = _posts
        .where((post) => post.id.startsWith('local-'))
        .map((post) => jsonEncode(post.toJson()))
        .toList();
    await _prefs.setLocalForumPostsJson(local);
  }
}
