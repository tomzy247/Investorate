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
import '../../../core/widgets/metrics_icon.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../../core/widgets/reaction_row.dart';
import '../../shell/domain/app_config.dart';
import '../../videos/presentation/widgets/metrics_video_pip_floater.dart';
import '../domain/story.dart';
import 'widgets/metrics_from_video_chip.dart';
import 'widgets/metrics_key_numbers_card.dart';
import 'widgets/metrics_up_next_section.dart';
import '../../videos/application/video_pip_notifier.dart';

final storyProvider = FutureProvider.family<Story, String>((ref, id) {
  return ref.watch(newsRepositoryProvider).fetchById(id);
});

class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.storyId});

  final String storyId;

  void _shareStory(Story story) {
    SharePlus.instance.share(
      ShareParams(
        text:
            '${story.headline}\nhttps://nairametrics.com/story/${story.id}',
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final engagement = ref.watch(engagementProvider);
    final storyAsync = ref.watch(storyProvider(storyId));
    final top10 = ref.watch(top10Provider).asData?.value ?? const <Story>[];
    final pip = ref.watch(videoPipProvider);
    final fromVideo = pip.appliesToStory(storyId) ||
        GoRouterState.of(context).uri.queryParameters['fromVideo'] == '1';

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && pip.appliesToStory(storyId)) {
          unawaited(ref.read(videoPipProvider.notifier).dismiss());
        }
      },
      child: Scaffold(
      backgroundColor: colors.bgSurface,
      appBar: AppBar(
        backgroundColor: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const SizedBox.shrink(),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
        ),
        actions: [
          storyAsync.maybeWhen(
            data: (story) => IconButton(
              tooltip: 'Share',
              onPressed: () => _shareStory(story),
              icon: MetricsIcon(
                asset: MetricsIcons.share,
                color: colors.iconPrimary,
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Stack(
        children: [
          storyAsync.when(
            loading: () => const MetricsLoadingState(
                  skeleton: MetricsLoadingSkeleton.article,
                ),
            error: (_, _) => const MetricsErrorState(message: 'Story not found.'),
            data: (story) {
              final reaction = engagement.reactions[story.id];
              final upNext = top10.where((item) => item.id != story.id).take(2);
              final readMinutes = estimateReadMinutes(story.body);

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  MetricsSpacing.lg,
                  MetricsSpacing.sm,
                  MetricsSpacing.lg,
                  pip.appliesToStory(storyId)
                      ? MetricsSpacing.xxl + 120
                      : MetricsSpacing.lg,
                ),
                children: [
                  if (fromVideo) ...[
                    MetricsFromVideoChip(
                      onTap: () async {
                        final videoId = pip.video?.id;
                        await ref.read(videoPipProvider.notifier).dismiss();
                        if (!context.mounted || videoId == null) return;
                        context.go('/videos/$videoId');
                      },
                    ),
                    const SizedBox(height: MetricsSpacing.lg),
                  ],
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
                    '${relativeTime(story.publishedAt)} · $readMinutes min read',
                    variant: MetricsTextVariant.labelSmall,
                    tone: MetricsTextTone.tertiary,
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
                    MetricsKeyNumbersCard(items: story.keyNumbers),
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
                          final engagement = ref.read(forumEngagementProvider);
                          final posts = await ref
                              .read(forumRepositoryProvider)
                              .fetchFeed(
                                followingOnly: false,
                                followedIds: engagement.followedIds,
                                blockedIds: engagement.blockedIds,
                                hiddenPostIds: engagement.reportedIds,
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
                    onReact: (value) => ref
                        .read(engagementProvider.notifier)
                        .react(story.id, value),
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
                    onShare: () => _shareStory(story),
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  MetricsUpNextSection(stories: upNext.toList()),
                ],
              );
            },
          ),
          if (pip.appliesToStory(storyId))
            const MetricsVideoPipFloater(),
        ],
      ),
    ),
    );
  }
}