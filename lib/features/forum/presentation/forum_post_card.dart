import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../news/data/mock_news_data.dart';
import '../data/mock_forum_data.dart';
import '../domain/forum.dart';

class ForumPostCard extends ConsumerWidget {
  const ForumPostCard({
    super.key,
    required this.post,
    this.onOpen,
    this.compact = false,
  });

  final ForumPost post;
  final VoidCallback? onOpen;
  final bool compact;

  Future<void> _requireSignIn(BuildContext context, String reason) {
    return context.push('/auth?reason=$reason');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final author = mockForumUsers.firstWhere(
      (user) => user.id == post.authorId,
      orElse: () => mockForumUsers.first,
    );
    final engagement = ref.watch(forumEngagementProvider);
    final liked = engagement.likedIds.contains(post.id);
    final reposted = engagement.repostedIds.contains(post.id);
    final quoted = post.quotedPostId == null
        ? null
        : ref.watch(forumPostProvider(post.quotedPostId!)).asData?.value;
    final story = post.storyId == null
        ? null
        : mockStories.where((item) => item.id == post.storyId).firstOrNull;

    return Material(
      color: colors.bgSurface,
      borderRadius: MetricsRadius.lgAll,
      child: InkWell(
        onTap: onOpen,
        borderRadius: MetricsRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(MetricsSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.pinned)
                const Padding(
                  padding: EdgeInsets.only(bottom: MetricsSpacing.sm),
                  child: MetricsText(
                    'Pinned',
                    variant: MetricsTextVariant.labelSmall,
                    tone: MetricsTextTone.link,
                  ),
                ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: colors.bgAccentSubtle,
                    child: MetricsText(
                      author.name.characters.first,
                      tone: MetricsTextTone.link,
                    ),
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => context.push('/forum/user/${author.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetricsText(
                            author.name,
                            variant: MetricsTextVariant.titleSmall,
                          ),
                          MetricsText(
                            '@${author.handle} · ${relativeTime(post.createdAt)}',
                            variant: MetricsTextVariant.labelSmall,
                            tone: MetricsTextTone.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Post actions',
                    onSelected: (value) async {
                      if (value == 'report') {
                        final ok = await ref
                            .read(forumEngagementProvider.notifier)
                            .reportPost(post.id);
                        if (!ok && context.mounted) {
                          await _requireSignIn(
                            context,
                            'Sign in to report posts.',
                          );
                          return;
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: MetricsText(
                                'Report sent to moderators.',
                                tone: MetricsTextTone.onBrand,
                              ),
                            ),
                          );
                        }
                      }
                      if (value == 'block') {
                        final ok = await ref
                            .read(forumEngagementProvider.notifier)
                            .blockUser(post.authorId);
                        if (!ok && context.mounted) {
                          await _requireSignIn(
                            context,
                            'Sign in to block users.',
                          );
                        }
                      }
                      if (value == 'quote') {
                        if (!ref.read(authProvider).isSignedIn) {
                          if (context.mounted) {
                            await _requireSignIn(
                              context,
                              'Sign in to quote posts.',
                            );
                          }
                          return;
                        }
                        if (context.mounted) {
                          await context.push(
                            '/forum/compose?quote=${post.id}',
                          );
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'quote',
                        child: MetricsText('Quote post'),
                      ),
                      const PopupMenuItem(
                        value: 'report',
                        child: MetricsText('Report post'),
                      ),
                      if (post.authorId != currentForumUserId)
                        const PopupMenuItem(
                          value: 'block',
                          child: MetricsText('Block user'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.md),
              _PostBody(body: post.body),
              if (tickersIn(post.body).isNotEmpty) ...[
                const SizedBox(height: MetricsSpacing.sm),
                Wrap(
                  spacing: MetricsSpacing.sm,
                  children: [
                    for (final ticker in tickersIn(post.body))
                      ActionChip(
                        label: MetricsText('\$$ticker'),
                        onPressed: () => _showTickerStories(context, ticker),
                      ),
                  ],
                ),
              ],
              if (quoted != null) ...[
                const SizedBox(height: MetricsSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(MetricsSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.bgSubtle,
                    borderRadius: MetricsRadius.mdAll,
                    border: Border.all(color: colors.borderDefault),
                  ),
                  child: MetricsText(
                    quoted.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              if (story != null) ...[
                const SizedBox(height: MetricsSpacing.md),
                ActionChip(
                  label: MetricsText(
                    story.headline,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => context.go('/news/story/${story.id}'),
                ),
              ],
              if (!compact) ...[
                const SizedBox(height: MetricsSpacing.sm),
                Wrap(
                  spacing: MetricsSpacing.xs,
                  children: [
                    _CountButton(
                      tooltip: 'Reply',
                      icon: Icons.mode_comment_outlined,
                      label: '${post.replyCount}',
                      onPressed: onOpen ??
                          () => context.push('/forum/post/${post.id}'),
                    ),
                    _CountButton(
                      tooltip: reposted ? 'Undo repost' : 'Repost',
                      icon: Icons.repeat,
                      label: '${post.repostCount + (reposted ? 1 : 0)}',
                      selected: reposted,
                      onPressed: () async {
                        final ok = await ref
                            .read(forumEngagementProvider.notifier)
                            .toggleRepost(post.id);
                        if (!ok && context.mounted) {
                          await _requireSignIn(
                            context,
                            'Sign in to repost.',
                          );
                        }
                      },
                    ),
                    _CountButton(
                      tooltip: liked ? 'Unlike' : 'Like',
                      icon: liked ? Icons.favorite : Icons.favorite_border,
                      label: '${post.likeCount + (liked ? 1 : 0)}',
                      selected: liked,
                      onPressed: () async {
                        final ok = await ref
                            .read(forumEngagementProvider.notifier)
                            .toggleLike(post.id);
                        if (!ok && context.mounted) {
                          await _requireSignIn(
                            context,
                            'Sign in to like posts.',
                          );
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Share',
                      onPressed: () {
                        SharePlus.instance.share(
                          ShareParams(
                            text:
                                '${post.body}\nhttps://nairametrics.com/forum/${post.id}',
                          ),
                        );
                      },
                      icon: const Icon(Icons.ios_share, size: 18),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  const _PostBody({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in tickerPattern.allMatches(body)) {
      if (match.start > start) {
        spans.add(TextSpan(text: body.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: MetricsText.styleOf(
            context,
            variant: MetricsTextVariant.bodyLarge,
            tone: MetricsTextTone.link,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      start = match.end;
    }
    if (start < body.length) {
      spans.add(TextSpan(text: body.substring(start)));
    }

    return Text.rich(
      TextSpan(
        style: MetricsText.styleOf(
          context,
          variant: MetricsTextVariant.bodyLarge,
        ),
        children: spans,
      ),
    );
  }
}

void _showTickerStories(BuildContext context, String ticker) {
  final related = mockStories
      .where((story) {
        final haystack = '${story.headline} ${story.body}'.toUpperCase();
        if (haystack.contains(ticker)) return true;
        if (ticker.contains('BANK') && haystack.contains('BANK')) {
          return true;
        }
        if (ticker.contains('DANGOTE') && haystack.contains('CEMENT')) {
          return true;
        }
        return false;
      })
      .take(4)
      .toList();
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          MetricsText(
            '\$$ticker stories',
            variant: MetricsTextVariant.titleMedium,
          ),
          const SizedBox(height: MetricsSpacing.md),
          if (related.isEmpty)
            const MetricsText('No related stories in the mock feed yet.')
          else
            for (final story in related)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: MetricsText(story.headline),
                subtitle: MetricsText(
                  story.category.label,
                  tone: MetricsTextTone.secondary,
                ),
                onTap: () {
                  Navigator.pop(context);
                    context.go('/news/story/${story.id}');
                },
              ),
        ],
      );
    },
  );
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 18,
        color: selected ? colors.iconAccent : colors.iconSecondary,
      ),
      label: MetricsText(label, variant: MetricsTextVariant.labelLarge),
    );
  }
}
