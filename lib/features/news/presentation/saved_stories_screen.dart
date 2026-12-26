import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_news_data.dart';
import '../../videos/data/mock_video_data.dart';

class SavedStoriesScreen extends ConsumerWidget {
  const SavedStoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final savedStoryIds = ref.watch(engagementProvider).savedIds;
    final savedVideoIds = ref.watch(videoEngagementProvider).savedIds;
    final stories =
        mockStories.where((story) => savedStoryIds.contains(story.id)).toList();
    final videos =
        mockVideos.where((video) => savedVideoIds.contains(video.id)).toList();
    final isEmpty = stories.isEmpty && videos.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Saved',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: !auth.isSignedIn
          ? MetricsEmptyState(
              title: 'Sign in to sync saved items',
              message: 'Saved stories and videos follow your account.',
              actionLabel: 'Sign in',
              onAction: () => context.push('/auth'),
            )
          : isEmpty
              ? const MetricsEmptyState(
                  title: 'Nothing saved yet',
                  message: 'Tap the bookmark on a story or video to keep it here.',
                )
              : ListView(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  children: [
                    if (stories.isNotEmpty) ...[
                      const MetricsText(
                        'Stories',
                        variant: MetricsTextVariant.titleMedium,
                      ),
                      const SizedBox(height: MetricsSpacing.sm),
                      for (final story in stories)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: MetricsText(story.headline),
                          subtitle: MetricsText(
                            story.category.label,
                            tone: MetricsTextTone.secondary,
                          ),
                          onTap: () => context.push('/news/story/${story.id}'),
                        ),
                    ],
                    if (videos.isNotEmpty) ...[
                      const SizedBox(height: MetricsSpacing.lg),
                      const MetricsText(
                        'Videos',
                        variant: MetricsTextVariant.titleMedium,
                      ),
                      const SizedBox(height: MetricsSpacing.sm),
                      for (final video in videos)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: MetricsText(video.title),
                          subtitle: MetricsText(
                            video.category.label,
                            tone: MetricsTextTone.secondary,
                          ),
                          onTap: () => context.go('/videos/${video.id}'),
                        ),
                    ],
                  ],
                ),
    );
  }
}
