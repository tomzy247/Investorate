import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_forum_data.dart';
import '../domain/forum.dart';
import 'forum_post_card.dart';
import 'widgets/metrics_forum_thread_reply_branch.dart';

class ForumThreadScreen extends ConsumerStatefulWidget {
  const ForumThreadScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<ForumThreadScreen> createState() => _ForumThreadScreenState();
}

class _ForumThreadScreenState extends ConsumerState<ForumThreadScreen> {
  final _replyController = TextEditingController();
  bool _sending = false;

  /// When null, replies attach to the thread root ([ForumThreadScreen.postId]).
  String? _replyTargetId;

  String get _replyParentId => _replyTargetId ?? widget.postId;

  @override
  void didUpdateWidget(covariant ForumThreadScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) {
      _replyTargetId = null;
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _focusReplyTo(ForumPost target) {
    setState(() => _replyTargetId = target.id);
    final author = forumAuthorFor(target.authorId);
    _replyController
      ..text = ''
      ..selection = TextSelection.collapsed(offset: 0);
    FocusScope.of(context).requestFocus(FocusNode());
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: MetricsText('Replying to @${author.handle}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _sendReply() async {
    final auth = ref.read(authProvider);
    if (!auth.isSignedIn) {
      await context.push('/auth?reason=Sign in to reply in Forum.');
      return;
    }
    final engagement = ref.read(forumEngagementProvider);
    if (!engagement.guidelinesAccepted) {
      final accepted = await context.push<bool>('/forum/guidelines?first=1');
      if (accepted != true) return;
    }
    final body = _replyController.text.trim();
    if (body.isEmpty) return;
    setState(() => _sending = true);
    await ref.read(forumRepositoryProvider).createReply(
          authorId: currentForumUserId,
          postId: _replyParentId,
          body: body,
        );
    ref.read(analyticsProvider).track(
          'forum_reply',
          tab: 'forum',
          properties: {
            'post_id': widget.postId,
            'parent_id': _replyParentId,
          },
        );
    final parentId = _replyParentId;
    _replyController.clear();
    setState(() => _replyTargetId = null);
    ref.invalidate(forumRepliesProvider(widget.postId));
    ref.invalidate(forumRepliesProvider(parentId));
    ref.invalidate(forumPostProvider(widget.postId));
    ref.invalidate(forumPostProvider(parentId));
    ref.invalidate(forumFeedProvider);
    if (mounted) setState(() => _sending = false);
  }

  String _composerHint() {
    if (_replyTargetId == null) {
      final root = ref.read(forumPostProvider(widget.postId)).asData?.value;
      if (root == null) return 'Write a reply';
      final author = forumAuthorFor(root.authorId);
      return 'Reply to @${author.handle}';
    }
    final parent = ref.read(forumPostProvider(_replyParentId)).asData?.value;
    if (parent != null) {
      final author = forumAuthorFor(parent.authorId);
      return 'Reply to @${author.handle}';
    }
    return 'Write a reply';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final postAsync = ref.watch(forumPostProvider(widget.postId));
    final repliesAsync = ref.watch(forumRepliesProvider(widget.postId));
    final limit = ref.watch(remoteConfigProvider).asData?.value.forumCharacterLimit ??
        280;

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      appBar: AppBar(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        title: const MetricsText(
          'Thread',
          variant: MetricsTextVariant.headlineSmall,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: postAsync.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.forum,
            ),
        error: (_, _) => const MetricsErrorState(message: 'Post not found.'),
        data: (post) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    ForumPostCard(
                      post: post,
                      onOpen: null,
                      onReplyTap: () => _focusReplyTo(post),
                      showDivider: false,
                    ),
                    Divider(height: 1, color: colors.borderDefault),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MetricsSpacing.lg,
                        MetricsSpacing.md,
                        MetricsSpacing.lg,
                        MetricsSpacing.sm,
                      ),
                      child: MetricsText(
                        '${post.replyCount} replies · Top first',
                        variant: MetricsTextVariant.labelMedium,
                        tone: MetricsTextTone.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                              MetricsForumThreadReplyBranch(
                                reply: reply,
                                onReplyTap: _focusReplyTo,
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: MetricsSpacing.lg),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.borderDefault),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MetricsSpacing.lg,
                    MetricsSpacing.sm,
                    MetricsSpacing.lg,
                    MetricsSpacing.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          maxLength: limit,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: _composerHint(),
                            filled: true,
                            fillColor: colors.bgSubtle,
                            border: OutlineInputBorder(
                              borderRadius: MetricsRadius.fullAll,
                              borderSide: BorderSide.none,
                            ),
                            counterText: '',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: MetricsSpacing.md,
                              vertical: MetricsSpacing.sm,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: MetricsSpacing.sm),
                      FilledButton(
                        onPressed: _sending ? null : _sendReply,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.bgAccent,
                          foregroundColor: colors.textOnAccent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: MetricsSpacing.lg,
                            vertical: MetricsSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: MetricsRadius.fullAll,
                          ),
                        ),
                        child: MetricsText(
                          _sending ? '…' : 'Reply',
                          color: colors.textOnAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}