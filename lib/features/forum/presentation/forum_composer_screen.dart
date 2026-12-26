import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../news/data/mock_news_data.dart';
import '../data/mock_forum_data.dart';

class ForumComposerScreen extends ConsumerStatefulWidget {
  const ForumComposerScreen({
    super.key,
    this.quotedPostId,
    this.storyId,
  });

  final String? quotedPostId;
  final String? storyId;

  @override
  ConsumerState<ForumComposerScreen> createState() =>
      _ForumComposerScreenState();
}

class _ForumComposerScreenState extends ConsumerState<ForumComposerScreen> {
  final _controller = TextEditingController();
  String? _storyId;
  bool _posting = false;

  @override
  void initState() {
    super.initState();
    _storyId = widget.storyId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = ref.read(authProvider);
    if (!auth.isSignedIn) {
      await context.push('/auth?reason=Sign in to post in Forum.');
      return;
    }
    final engagement = ref.read(forumEngagementProvider);
    if (!engagement.guidelinesAccepted) {
      final accepted = await context.push<bool>('/forum/guidelines?first=1');
      if (accepted != true) return;
    }
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    setState(() => _posting = true);
    final post = await ref.read(forumRepositoryProvider).createPost(
          authorId: currentForumUserId,
          body: body,
          quotedPostId: widget.quotedPostId,
          storyId: _storyId,
        );
    ref.read(analyticsProvider).track(
          'forum_post',
          tab: 'forum',
          properties: {'post_id': post.id},
        );
    ref.invalidate(forumFeedProvider);
    if (!mounted) return;
    context.go('/forum/post/${post.id}');
  }

  @override
  Widget build(BuildContext context) {
    final limit = ref.watch(remoteConfigProvider).asData?.value.forumCharacterLimit ??
        280;
    final quoted = widget.quotedPostId == null
        ? null
        : ref.watch(forumPostProvider(widget.quotedPostId!)).asData?.value;
    final story = _storyId == null
        ? null
        : mockStories.where((item) => item.id == _storyId).firstOrNull;
    final storyIds = mockStories.map((item) => item.id).toSet();
    final selectedStory =
        _storyId != null && storyIds.contains(_storyId) ? _storyId! : '';

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'New post',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          TextField(
            controller: _controller,
            maxLength: limit,
            minLines: 5,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Share a market view. Use \$TICKER to tag a stock.',
            ),
          ),
          if (quoted != null) ...[
            const SizedBox(height: MetricsSpacing.md),
            const MetricsText(
              'Quoting',
              variant: MetricsTextVariant.labelMedium,
            ),
            const SizedBox(height: MetricsSpacing.sm),
            MetricsText(quoted.body),
          ],
          const SizedBox(height: MetricsSpacing.lg),
          DropdownButtonFormField<String>(
            initialValue: selectedStory,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Attach a Nairametrics story',
            ),
            items: [
              const DropdownMenuItem(
                value: '',
                child: MetricsText('None'),
              ),
              for (final item in mockStories)
                DropdownMenuItem(
                  value: item.id,
                  child: MetricsText(
                    item.headline,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(
              () => _storyId = (value == null || value.isEmpty) ? null : value,
            ),
          ),
          if (story != null) ...[
            const SizedBox(height: MetricsSpacing.sm),
            MetricsText(story.headline),
          ],
          const SizedBox(height: MetricsSpacing.xxl),
          MetricsButton(
            label: _posting ? 'Posting…' : 'Post',
            onPressed: _posting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
