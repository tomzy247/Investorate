import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../data/mock_forum_data.dart';
import '../../domain/forum.dart';
import '../forum_post_card.dart';

class MetricsForumThreadReplyBranch extends ConsumerWidget {
  const MetricsForumThreadReplyBranch({
    super.key,
    required this.reply,
    required this.onReplyTap,
    this.depth = 0,
  });

  final ForumPost reply;
  final ValueChanged<ForumPost> onReplyTap;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nestedAsync = ref.watch(forumRepliesProvider(reply.id));
    final indent = depth > 0 ? MetricsSpacing.lg + (depth - 1) * MetricsSpacing.md : 0.0;

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ForumPostCard(
            post: reply,
            showActionBar: true,
            onOpen: null,
            onReplyTap: () => onReplyTap(reply),
          ),
          nestedAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (nested) {
              if (nested.isEmpty) return const SizedBox.shrink();
              return Column(
                children: [
                  for (final child in nested)
                    MetricsForumThreadReplyBranch(
                      reply: child,
                      depth: depth + 1,
                      onReplyTap: onReplyTap,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

ForumUser forumAuthorFor(String authorId) {
  return mockForumUsers.firstWhere(
    (user) => user.id == authorId,
    orElse: () => mockForumUsers.first,
  );
}