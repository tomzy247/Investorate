import 'package:flutter_test/flutter_test.dart';
import 'package:metrics/core/storage/app_prefs.dart';
import 'package:metrics/features/forum/data/mock_forum_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('forum repository creates posts and replies and persists them', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPrefs(await SharedPreferences.getInstance());
    final repository = MockForumRepository(prefs);

    final post = await repository.createPost(
      authorId: 'me',
      body: 'Watching \$GTCO into the close.',
      storyId: 's4',
    );
    await repository.createReply(
      authorId: 'me',
      postId: post.id,
      body: 'Volume still matters.',
    );

    final feed = await repository.fetchFeed(
      followingOnly: false,
      followedIds: const {},
      blockedIds: const {},
      hiddenPostIds: const {},
    );
    final replies = await repository.fetchReplies(post.id);
    final restored = MockForumRepository(prefs);
    final restoredPost = await restored.fetchPost(post.id);

    expect(feed.any((item) => item.id == post.id), isTrue);
    expect(replies, hasLength(1));
    expect(restoredPost.body, 'Watching \$GTCO into the close.');
    expect((await restored.fetchReplies(post.id)).single.body, 'Volume still matters.');
  });
}
