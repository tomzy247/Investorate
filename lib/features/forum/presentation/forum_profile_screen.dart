import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_forum_data.dart';
import 'forum_post_card.dart';

class ForumProfileScreen extends ConsumerWidget {
  const ForumProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(forumUserProvider(userId));
    final postsAsync = ref.watch(forumUserPostsProvider(userId));
    final engagement = ref.watch(forumEngagementProvider);
    final following = engagement.followedIds.contains(userId);

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Profile',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: userAsync.when(
        loading: () => const MetricsLoadingState(),
        error: (_, _) => const MetricsErrorState(message: 'Profile not found.'),
        data: (user) {
          return ListView(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            children: [
              MetricsText(
                user.name,
                variant: MetricsTextVariant.headlineSmall,
              ),
              MetricsText(
                '@${user.handle}',
                tone: MetricsTextTone.secondary,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(user.bio),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(
                '${user.followerCount} followers',
                tone: MetricsTextTone.secondary,
              ),
              if (user.id != currentForumUserId) ...[
                const SizedBox(height: MetricsSpacing.lg),
                MetricsButton(
                  label: following ? 'Following' : 'Follow',
                  variant: following
                      ? MetricsButtonVariant.secondary
                      : MetricsButtonVariant.primary,
                  onPressed: () async {
                    final ok = await ref
                        .read(forumEngagementProvider.notifier)
                        .toggleFollow(user.id);
                    if (!ok && context.mounted) {
                      await context.push(
                        '/auth?reason=Sign in to follow readers.',
                      );
                    }
                  },
                ),
              ],
              const SizedBox(height: MetricsSpacing.xxl),
              const MetricsText(
                'Posts',
                variant: MetricsTextVariant.titleMedium,
              ),
              const SizedBox(height: MetricsSpacing.md),
              postsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: MetricsSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) =>
                    const MetricsText('Posts could not be loaded.'),
                data: (posts) {
                  if (posts.isEmpty) {
                    return const MetricsText('No posts yet.');
                  }
                  return Column(
                    children: [
                      for (final post in posts) ...[
                        ForumPostCard(
                          post: post,
                          onOpen: () => context.push('/forum/post/${post.id}'),
                        ),
                        const SizedBox(height: MetricsSpacing.md),
                      ],
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
