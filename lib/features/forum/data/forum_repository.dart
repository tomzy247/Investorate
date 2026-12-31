import '../domain/forum.dart';

abstract class ForumRepository {
  Future<List<ForumPost>> fetchFeed({
    required bool followingOnly,
    required Set<String> followedIds,
    required Set<String> blockedIds,
    required Set<String> hiddenPostIds,
  });

  Future<ForumPost> fetchPost(String id);
  Future<List<ForumPost>> fetchReplies(String postId);
  Future<ForumUser> fetchUser(String id);
  Future<List<ForumPost>> fetchUserPosts(String userId);
  Future<List<ForumPost>> fetchUserReplies(String userId);
  Future<ForumPost> createPost({
    required String authorId,
    required String body,
    String? quotedPostId,
    String? storyId,
  });
  Future<ForumPost> createReply({
    required String authorId,
    required String postId,
    required String body,
  });
}
