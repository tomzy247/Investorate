import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_avatar_button.dart';
import '../../../core/widgets/metrics_segmented_control.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import 'forum_post_card.dart';

class ForumHomeScreen extends ConsumerWidget {
  const ForumHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(forumFeedProvider);
    final followingOnly = ref.watch(forumFollowingOnlyProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Forum',
          variant: MetricsTextVariant.headlineSmall,
        ),
        actions: [
          IconButton(
            tooltip: 'Community guidelines',
            onPressed: () => context.push('/forum/guidelines'),
            icon: const Icon(Icons.menu_book_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: MetricsSpacing.sm),
            child: MetricsAvatarButton(
              size: 32,
              onPressed: () => context.push('/profile'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (!auth.isSignedIn) {
            await context.push(
              '/auth?reason=Sign in to post in Forum.',
            );
            return;
          }
          if (context.mounted) await context.push('/forum/compose');
        },
        icon: const Icon(Icons.edit_outlined),
        label: const MetricsText(
          'Post',
          variant: MetricsTextVariant.labelLarge,
          tone: MetricsTextTone.onAccent,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(forumFeedProvider);
          await ref.read(forumFeedProvider.future);
        },
        child: feed.when(
          loading: () => const MetricsLoadingState(label: 'Loading Forum'),
          error: (_, _) => MetricsErrorState(
            message: 'Forum could not be loaded.',
            onRetry: () => ref.invalidate(forumFeedProvider),
          ),
          data: (posts) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                MetricsSpacing.lg,
                MetricsSpacing.sm,
                MetricsSpacing.lg,
                96,
              ),
              children: [
                const MetricsText(
                  'Market conversation',
                  variant: MetricsTextVariant.headlineLarge,
                ),
                const SizedBox(height: MetricsSpacing.sm),
                const MetricsText(
                  'Discuss stories, tickers and the day’s moves. Guests can read; posting needs an account.',
                ),
                const SizedBox(height: MetricsSpacing.lg),
                MetricsSegmentedControl(
                  labels: const ['For you', 'Following'],
                  selectedIndex: followingOnly ? 1 : 0,
                  onSelected: (index) {
                    if (index == 1 && !auth.isSignedIn) {
                      context.push(
                        '/auth?reason=Sign in to see people you follow.',
                      );
                      return;
                    }
                    ref
                        .read(forumFollowingOnlyProvider.notifier)
                        .setFollowingOnly(index == 1);
                  },
                ),
                const SizedBox(height: MetricsSpacing.lg),
                if (posts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: MetricsSpacing.xxl),
                    child: MetricsEmptyState(
                      title: followingOnly
                          ? 'No posts from people you follow'
                          : 'No posts yet',
                      message: followingOnly
                          ? 'Follow readers from a profile to fill this feed.'
                          : 'Be the first to start a thread.',
                    ),
                  )
                else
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
      ),
    );
  }
}
