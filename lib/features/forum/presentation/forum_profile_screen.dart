import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_segmented_control.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_forum_data.dart';
import '../domain/forum.dart';
import 'forum_post_card.dart';
import 'widgets/metrics_forum_report_sheets.dart';

class ForumProfileScreen extends ConsumerStatefulWidget {
  const ForumProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<ForumProfileScreen> createState() => _ForumProfileScreenState();
}

class _ForumProfileScreenState extends ConsumerState<ForumProfileScreen> {
  int _tabIndex = 0;

  String _forumInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (name.isEmpty) return '?';
    return name.length >= 2
        ? name.substring(0, 2).toUpperCase()
        : name[0].toUpperCase();
  }

  int _displayPostCount(ForumUser user, List<ForumPost> posts) {
    return user.postCount ?? posts.length;
  }

  void _shareProfile(ForumUser user) {
    SharePlus.instance.share(
      ShareParams(
        text:
            '${user.name} (@${user.handle}) on METRICS Forum\nhttps://nairametrics.com/forum/user/${user.id}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final userAsync = ref.watch(forumUserProvider(widget.userId));
    final postsAsync = ref.watch(forumUserPostsProvider(widget.userId));
    final repliesAsync = ref.watch(forumUserRepliesProvider(widget.userId));
    final engagement = ref.watch(forumEngagementProvider);
    final following = engagement.followedIds.contains(widget.userId);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      appBar: AppBar(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Share profile',
            onPressed: userAsync.asData?.value == null
                ? null
                : () => _shareProfile(userAsync.asData!.value),
            icon: Icon(Icons.ios_share, color: colors.iconPrimary),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.forum,
            ),
        error: (_, _) => const MetricsErrorState(message: 'Profile not found.'),
        data: (user) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MetricsSpacing.lg,
                        MetricsSpacing.sm,
                        MetricsSpacing.lg,
                        MetricsSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: colors.bgSubtle,
                                child: MetricsText(
                                  _forumInitials(user.name),
                                  variant: MetricsTextVariant.headlineSmall,
                                  color: colors.textLink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              if (user.id != currentForumUserId) ...[
                                FilledButton(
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
                                  style: FilledButton.styleFrom(
                                    backgroundColor: following
                                        ? colors.bgSubtle
                                        : colors.bgAccent,
                                    foregroundColor: following
                                        ? colors.textPrimary
                                        : colors.textOnAccent,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: MetricsSpacing.xl,
                                      vertical: MetricsSpacing.sm,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: MetricsRadius.fullAll,
                                      side: following
                                          ? BorderSide(
                                              color: colors.borderDefault,
                                            )
                                          : BorderSide.none,
                                    ),
                                  ),
                                  child: MetricsText(
                                    following ? 'Following' : 'Follow',
                                    fontWeight: FontWeight.w700,
                                    color: following
                                        ? colors.textPrimary
                                        : colors.textOnAccent,
                                  ),
                                ),
                                const SizedBox(width: MetricsSpacing.sm),
                                OutlinedButton(
                                  onPressed: () => _showProfileMenu(context, user),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(44, 44),
                                    padding: EdgeInsets.zero,
                                    shape: const CircleBorder(),
                                    side: BorderSide(color: colors.borderDefault),
                                  ),
                                  child: Icon(
                                    Icons.more_horiz,
                                    color: colors.iconPrimary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          Row(
                            children: [
                              Flexible(
                                child: MetricsText(
                                  user.name,
                                  variant: MetricsTextVariant.headlineSmall,
                                  fontWeight: FontWeight.w800,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (user.verified) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.verified,
                                  size: 20,
                                  color: colors.textLink,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: MetricsSpacing.xs),
                          MetricsText(
                            user.joinedAt == null
                                ? '@${user.handle}'
                                : '@${user.handle} · ${formatForumJoined(user.joinedAt!)}',
                            variant: MetricsTextVariant.bodyMedium,
                            tone: MetricsTextTone.secondary,
                          ),
                          const SizedBox(height: MetricsSpacing.md),
                          MetricsText(
                            user.bio,
                            variant: MetricsTextVariant.bodyLarge,
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          postsAsync.when(
                            loading: () => _ProfileStatsRow(
                              followers: user.followerCount,
                              following: user.followingCount,
                              posts: user.postCount ?? 0,
                            ),
                            error: (_, _) => _ProfileStatsRow(
                              followers: user.followerCount,
                              following: user.followingCount,
                              posts: user.postCount ?? 0,
                            ),
                            data: (posts) => _ProfileStatsRow(
                              followers: user.followerCount,
                              following: user.followingCount,
                              posts: _displayPostCount(user, posts),
                            ),
                          ),
                          if (user.disclosedHolds.isNotEmpty) ...[
                            const SizedBox(height: MetricsSpacing.md),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: MetricsSpacing.md,
                                vertical: MetricsSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: colors.bgSubtle,
                                borderRadius: MetricsRadius.mdAll,
                              ),
                              child: MetricsText(
                                'Holds: ${user.disclosedHolds.join(', ')} (self-disclosed)',
                                variant: MetricsTextVariant.bodyMedium,
                                tone: MetricsTextTone.secondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Divider(height: 1, color: colors.borderDefault),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MetricsSpacing.lg,
                        MetricsSpacing.md,
                        MetricsSpacing.lg,
                        MetricsSpacing.sm,
                      ),
                      child: MetricsSegmentedControl(
                        expanded: true,
                        labels: const ['Posts', 'Replies'],
                        selectedIndex: _tabIndex,
                        onSelected: (index) =>
                            setState(() => _tabIndex = index),
                      ),
                    ),
                    if (_tabIndex == 0)
                      postsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(MetricsSpacing.xl),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => const Padding(
                          padding: EdgeInsets.all(MetricsSpacing.lg),
                          child: MetricsText('Posts could not be loaded.'),
                        ),
                        data: (posts) {
                          if (posts.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(MetricsSpacing.lg),
                              child: MetricsText('No posts yet.'),
                            );
                          }
                          return Column(
                            children: [
                              for (final post in posts)
                                ForumPostCard(
                                  post: post,
                                  onOpen: () =>
                                      context.push('/forum/post/${post.id}'),
                                ),
                            ],
                          );
                        },
                      )
                    else
                      repliesAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(MetricsSpacing.xl),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => const Padding(
                          padding: EdgeInsets.all(MetricsSpacing.lg),
                          child: MetricsText('Replies could not be loaded.'),
                        ),
                        data: (replies) {
                          if (replies.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(MetricsSpacing.lg),
                              child: MetricsText('No replies yet.'),
                            );
                          }
                          return Column(
                            children: [
                              for (final reply in replies)
                                ForumPostCard(
                                  post: reply,
                                  onOpen: () {
                                    final threadId = reply.replyToId;
                                    if (threadId != null) {
                                      context.push('/forum/post/$threadId');
                                    }
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showProfileMenu(BuildContext context, ForumUser user) async {
    final colors = context.colors;
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.bgSurface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: const MetricsText('Block user'),
              onTap: () => Navigator.pop(context, 'block'),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const MetricsText('Report profile'),
              onTap: () => Navigator.pop(context, 'report'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'block') {
      final ok = await ref
          .read(forumEngagementProvider.notifier)
          .blockUser(user.id);
      if (!ok && context.mounted) {
        await context.push('/auth?reason=Sign in to block users.');
      }
    }
    if (action == 'report' && context.mounted) {
      await showForumReportUserFlow(
        context: context,
        ref: ref,
        user: user,
      );
    }
  }
}

class _ProfileStatsRow extends StatelessWidget {
  const _ProfileStatsRow({
    required this.followers,
    required this.following,
    required this.posts,
  });

  final int followers;
  final int following;
  final int posts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: MetricsSpacing.lg,
      runSpacing: MetricsSpacing.xs,
      children: [
        _ProfileStat(value: followers, label: 'Followers'),
        _ProfileStat(value: following, label: 'Following'),
        _ProfileStat(value: posts, label: 'Posts'),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: MetricsText.styleOf(
          context,
          variant: MetricsTextVariant.bodyMedium,
          tone: MetricsTextTone.secondary,
        ),
        children: [
          TextSpan(
            text: _formatStatCount(value),
            style: MetricsText.styleOf(
              context,
              variant: MetricsTextVariant.bodyMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' $label'),
        ],
      ),
    );
  }

  String _formatStatCount(int count) =>
      NumberFormat.decimalPattern().format(count);
}