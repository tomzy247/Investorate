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

class ForumThreadScreen extends ConsumerStatefulWidget {
  const ForumThreadScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<ForumThreadScreen> createState() => _ForumThreadScreenState();
}

class _ForumThreadScreenState extends ConsumerState<ForumThreadScreen> {
  final _replyController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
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
          postId: widget.postId,
          body: body,
        );
    ref.read(analyticsProvider).track(
          'forum_reply',
          tab: 'forum',
          properties: {'post_id': widget.postId},
        );
    _replyController.clear();
    ref.invalidate(forumRepliesProvider(widget.postId));
    ref.invalidate(forumPostProvider(widget.postId));
    ref.invalidate(forumFeedProvider);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(forumPostProvider(widget.postId));
    final repliesAsync = ref.watch(forumRepliesProvider(widget.postId));
    final limit = ref.watch(remoteConfigProvider).asData?.value.forumCharacterLimit ??
        280;

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Thread',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: postAsync.when(
        loading: () => const MetricsLoadingState(),
        error: (_, _) => const MetricsErrorState(message: 'Post not found.'),
        data: (post) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  children: [
                    ForumPostCard(post: post),
                    const SizedBox(height: MetricsSpacing.lg),
                    const MetricsText(
                      'Replies',
                      variant: MetricsTextVariant.titleMedium,
                    ),
                    const SizedBox(height: MetricsSpacing.md),
                    repliesAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: MetricsSpacing.lg,
                        ),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) =>
                          const MetricsText('Replies could not be loaded.'),
                      data: (replies) {
                        if (replies.isEmpty) {
                          return const MetricsText('No replies yet.');
                        }
                        return Column(
                          children: [
                            for (final reply in replies) ...[
                              ForumPostCard(post: reply, compact: true),
                              const SizedBox(height: MetricsSpacing.sm),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  child: Column(
                    children: [
                      TextField(
                        controller: _replyController,
                        maxLength: limit,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Write a reply',
                        ),
                      ),
                      MetricsButton(
                        label: _sending ? 'Sending…' : 'Reply',
                        onPressed: _sending ? null : _sendReply,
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
