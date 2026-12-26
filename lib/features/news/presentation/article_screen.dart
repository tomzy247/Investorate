import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../../core/widgets/reaction_row.dart';
import '../../shell/domain/app_config.dart';
import '../domain/story.dart';

final storyProvider = FutureProvider.family<Story, String>((ref, id) {
  return ref.watch(newsRepositoryProvider).fetchById(id);
});

class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final engagement = ref.watch(engagementProvider);
    final storyAsync = ref.watch(storyProvider(storyId));
    final top10 = ref.watch(top10Provider).asData?.value ?? const <Story>[];

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Story',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: storyAsync.when(
        loading: () => const MetricsLoadingState(),
        error: (_, _) => const MetricsErrorState(message: 'Story not found.'),
        data: (story) {
          final reaction = engagement.reactions[story.id];
          final upNext = top10.where((item) => item.id != story.id).take(2);
          return ListView(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            children: [
              MetricsText(
                story.category.label.toUpperCase(),
                variant: MetricsTextVariant.labelMedium,
                tone: MetricsTextTone.link,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(
                story.headline,
                variant: MetricsTextVariant.headlineLarge,
              ),
              const SizedBox(height: MetricsSpacing.sm),
              MetricsText(
                relativeTime(story.publishedAt),
                variant: MetricsTextVariant.labelSmall,
              ),
              const SizedBox(height: MetricsSpacing.lg),
              ClipRRect(
                borderRadius: MetricsRadius.lgAll,
                child: Image.network(
                  story.imageUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 200,
                    color: colors.bgSubtle,
                  ),
                ),
              ),
              if (story.keyNumbers.isNotEmpty) ...[
                const SizedBox(height: MetricsSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.bgSubtle,
                    borderRadius: MetricsRadius.lgAll,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MetricsText(
                        'Key numbers',
                        variant: MetricsTextVariant.titleMedium,
                      ),
                      const SizedBox(height: MetricsSpacing.md),
                      for (final item in story.keyNumbers)
                        Padding(
                          padding: const EdgeInsets.only(bottom: MetricsSpacing.sm),
                          child: Row(
                            children: [
                              Expanded(child: MetricsText(item.label)),
                              MetricsText(
                                item.value,
                                variant: MetricsTextVariant.numeric,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: MetricsSpacing.lg),
              MetricsText(
                story.body,
                variant: MetricsTextVariant.article,
              ),
              const SizedBox(height: MetricsSpacing.lg),
              if ((ref.watch(remoteConfigProvider).asData?.value ??
                      AppRemoteConfig.phase3Fallback)
                  .forumEnabled) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      ref.read(analyticsProvider).track(
                            'discuss_in_forum',
                            tab: 'news',
                            properties: {'story_id': story.id},
                          );
                      final posts = await ref
                          .read(forumRepositoryProvider)
                          .fetchFeed(
                            followingOnly: false,
                            followedIds: const {},
                            blockedIds: const {},
                          );
                      if (!context.mounted) return;
                      final existing = posts.where(
                        (post) => post.storyId == story.id,
                      );
                      if (existing.isNotEmpty) {
                        context.go('/forum/post/${existing.first.id}');
                      } else {
                        context.go('/forum/compose?story=${story.id}');
                      }
                    },
                    icon: const Icon(Icons.forum_outlined),
                    label: const MetricsText(
                      'Discuss in Forum',
                      variant: MetricsTextVariant.labelLarge,
                      tone: MetricsTextTone.link,
                    ),
                  ),
                ),
                const SizedBox(height: MetricsSpacing.md),
              ],
              ReactionRow(
                upCount: story.upCount + (reaction == StoryReaction.up ? 1 : 0),
                fireCount:
                    story.fireCount + (reaction == StoryReaction.fire ? 1 : 0),
                downCount:
                    story.downCount + (reaction == StoryReaction.down ? 1 : 0),
                selected: reaction,
                onReact: (value) =>
                    ref.read(engagementProvider.notifier).react(story.id, value),
                saved: engagement.savedIds.contains(story.id),
                onSave: () async {
                  final ok = await ref
                      .read(engagementProvider.notifier)
                      .toggleSave(story.id);
                  if (!ok && context.mounted) {
                    unawaited(
                      context.push(
                        '/auth?reason=Sign in to save stories and sync across devices.',
                      ),
                    );
                  }
                },
                onShare: () {
                  SharePlus.instance.share(
                    ShareParams(
                      text:
                          '${story.headline}\nhttps://nairametrics.com/story/${story.id}',
                    ),
                  );
                },
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              const MetricsText(
                'Up next',
                variant: MetricsTextVariant.headlineSmall,
              ),
              const SizedBox(height: MetricsSpacing.md),
              for (final next in upNext)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: MetricsText(next.headline),
                  subtitle: MetricsText(
                    next.category.label,
                    tone: MetricsTextTone.secondary,
                  ),
                  onTap: () => context.push('/news/story/${next.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
