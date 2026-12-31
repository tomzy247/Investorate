import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_avatar_button.dart';
import '../../../core/widgets/metrics_icon_button.dart';
import '../../../core/widgets/metrics_segmented_control.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import 'forum_post_card.dart';
import 'widgets/metrics_forum_trending_strip.dart';
import 'widgets/metrics_forum_who_to_follow.dart';

class ForumHomeScreen extends ConsumerWidget {
  const ForumHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final feed = ref.watch(forumFeedProvider);
    final followingOnly = ref.watch(forumFollowingOnlyProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (!auth.isSignedIn) {
            await context.push('/auth?reason=Sign in to post in Forum.');
            return;
          }
          if (context.mounted) await context.push('/forum/compose');
        },
        backgroundColor: colors.bgAccent,
        foregroundColor: colors.textOnAccent,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(forumFeedProvider);
            await ref.read(forumFeedProvider.future);
          },
          child: feed.when(
            loading: () => const MetricsLoadingState(
                  skeleton: MetricsLoadingSkeleton.forum,
                ),
            error: (_, _) => MetricsErrorState(
              message: 'Forum could not be loaded.',
              onRetry: () => ref.invalidate(forumFeedProvider),
            ),
            data: (posts) {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MetricsSpacing.lg,
                        MetricsSpacing.sm,
                        MetricsSpacing.sm,
                        MetricsSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: MetricsText(
                              'Forum',
                              variant: MetricsTextVariant.headlineLarge,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          MetricsSearchButton(
                            onPressed: () => context.push('/news/search'),
                          ),
                          MetricsAvatarButton(
                            size: 36,
                            onPressed: () => context.push('/profile'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MetricsSpacing.lg,
                      ),
                      child: MetricsSegmentedControl(
                        labels: const ['For you', 'Following'],
                        selectedIndex: followingOnly ? 1 : 0,
                        expanded: true,
                        onSelected: (index) {
                          ref
                              .read(forumFollowingOnlyProvider.notifier)
                              .setFollowingOnly(index == 1);
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: MetricsSpacing.lg),
                  ),
                  if (followingOnly)
                    const SliverToBoxAdapter(
                      child: MetricsForumWhoToFollow(),
                    )
                  else
                    const SliverToBoxAdapter(
                      child: MetricsForumTrendingStrip(),
                    ),
                  if (posts.isEmpty && !followingOnly)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: MetricsEmptyState(
                        title: 'No posts yet',
                        message: 'Be the first to start a thread.',
                      ),
                    )
                  else if (posts.isEmpty && followingOnly)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(MetricsSpacing.xl),
                        child: MetricsEmptyState(
                          title: 'No posts from people you follow',
                          message: auth.isSignedIn
                              ? 'Follow accounts above to fill this feed.'
                              : 'Sign in and follow readers to see their posts here.',
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final post = posts[index];
                          return ForumPostCard(
                            post: post,
                            onOpen: () =>
                                context.push('/forum/post/${post.id}'),
                          );
                        },
                        childCount: posts.length,
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 96),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}