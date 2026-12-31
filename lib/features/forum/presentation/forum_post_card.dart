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
import '../../../core/widgets/metrics_ticker_chip.dart';
import '../../news/data/mock_news_data.dart';
import '../data/mock_forum_data.dart';
import '../domain/forum.dart';
import 'widgets/metrics_forum_report_sheets.dart';
import 'widgets/metrics_forum_story_link_card.dart';

class ForumPostCard extends ConsumerWidget {
  const ForumPostCard({
    super.key,
    required this.post,
    this.onOpen,
    this.onReplyTap,
    this.compact = false,
    this.showActionBar,
    this.showDivider = true,
  });

  final ForumPost post;
  final VoidCallback? onOpen;
  final VoidCallback? onReplyTap;
  final bool compact;
  final bool? showActionBar;
  final bool showDivider;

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
    final tickers = tickersIn(post.body);

    final actionsVisible = showActionBar ?? !compact;

    return Material(
      color: colors.bgCanvas,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MetricsSpacing.lg,
                MetricsSpacing.md,
                MetricsSpacing.lg,
                MetricsSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.pinned)
                    Padding(
                      padding: const EdgeInsets.only(bottom: MetricsSpacing.sm),
                      child: MetricsText(
                        'Pinned',
                        variant: MetricsTextVariant.labelSmall,
                        color: colors.textLink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/forum/user/${author.id}'),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: colors.bgSubtle,
                          child: MetricsText(
                            _forumInitials(author.name),
                            variant: MetricsTextVariant.labelMedium,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: MetricsSpacing.sm),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              context.push('/forum/user/${author.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: MetricsText(
                                      author.name,
                                      variant: MetricsTextVariant.labelLarge,
                                      fontWeight: FontWeight.w700,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (author.verified) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.verified,
                                      size: 16,
                                      color: colors.textLink,
                                    ),
                                  ],
                                ],
                              ),
                              MetricsText(
                                '@${author.handle} · ${formatForumTime(post.createdAt)}',
                                variant: MetricsTextVariant.labelSmall,
                                tone: MetricsTextTone.secondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Post actions',
                        icon: Icon(
                          Icons.more_horiz,
                          color: colors.iconSecondary,
                        ),
                        onSelected: (value) async {
                          if (value == 'report') {
                            await showForumReportPostFlow(
                              context: context,
                              ref: ref,
                              post: post,
                            );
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
                  const SizedBox(height: MetricsSpacing.sm),
                  _PostBody(body: post.body),
                  if (tickers.isNotEmpty) ...[
                    const SizedBox(height: MetricsSpacing.sm),
                    Wrap(
                      spacing: MetricsSpacing.sm,
                      runSpacing: MetricsSpacing.xs,
                      children: [
                        for (final ticker in tickers)
                          MetricsTickerChip(
                            ticker: ticker,
                            change: _changeForTicker(ticker),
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
                    MetricsForumStoryLinkCard(
                      story: story,
                      onTap: () => context.push('/news/story/${story.id}'),
                    ),
                  ],
                  if (actionsVisible) ...[
                    const SizedBox(height: MetricsSpacing.sm),
                    Row(
                      children: [
                        _ForumAction(
                          icon: Icons.chat_bubble_outline,
                          label: '${post.replyCount}',
                          onPressed: onReplyTap ??
                              onOpen ??
                              () => context.push('/forum/post/${post.id}'),
                        ),
                        _ForumAction(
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
                        _ForumAction(
                          icon: liked ? Icons.favorite : Icons.favorite_border,
                          label: '${post.likeCount + (liked ? 1 : 0)}',
                          selected: liked,
                          selectedColor: const Color(0xFFFF4B8B),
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
                        _ForumAction(
                          icon: Icons.ios_share,
                          label: '',
                          onPressed: () {
                            SharePlus.instance.share(
                              ShareParams(
                                text:
                                    '${post.body}\nhttps://nairametrics.com/forum/${post.id}',
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (showDivider)
              Divider(height: 1, color: colors.borderDefault),
          ],
        ),
      ),
    );
  }
}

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

double _changeForTicker(String ticker) {
  for (final story in mockStories) {
    if (story.ticker == ticker && story.tickerChange != null) {
      return story.tickerChange!;
    }
  }
  return switch (ticker) {
    'DANGCEM' => 8.04,
    'MTNN' => -2.10,
    'GTCO' => 3.12,
    'ZENITHBANK' => 2.41,
    _ => 0.0,
  };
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

class _ForumAction extends StatelessWidget {
  const _ForumAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.selectedColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool selected;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconColor = selected
        ? (selectedColor ?? colors.iconAccent)
        : colors.iconSecondary;

    return Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: MetricsSpacing.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: iconColor),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              MetricsText(
                label,
                variant: MetricsTextVariant.labelSmall,
                tone: MetricsTextTone.tertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}