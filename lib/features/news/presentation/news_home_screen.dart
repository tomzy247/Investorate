import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_breaking_banner.dart';
import '../../../core/widgets/metrics_avatar_button.dart';
import '../../../core/widgets/metrics_icon_button.dart';
import '../../../core/widgets/metrics_page_header.dart';
import '../../../core/widgets/metrics_segmented_control.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../../core/widgets/reaction_row.dart';
import 'story_card.dart';

class NewsHomeScreen extends ConsumerWidget {
  const NewsHomeScreen({super.key});

  Future<void> _requireSignIn(BuildContext context, WidgetRef ref) async {
    if (ref.read(authProvider).isSignedIn) return;
    await context.push('/auth?reason=Sign in to save stories and sync your Top 10.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final auth = ref.watch(authProvider);
    final personalized =
        ref.watch(personalizedFeedProvider) && auth.isSignedIn;
    final feed = ref.watch(top10Provider);
    final banner = ref.watch(bannerProvider);
    final dismissed = ref.watch(bannerDismissedProvider);
    final engagement = ref.watch(engagementProvider);
    final settings = ref.watch(settingsProvider);
    final title = auth.isSignedIn && auth.hasCategories
        ? 'Your Top 10'
        : 'Today’s Top 10';

    final physics = switch (settings.snapMode) {
      'free' => const BouncingScrollPhysics(),
      'card' => const PageScrollPhysics(),
      _ => const BouncingScrollPhysics(),
    };

    final forumOff =
        GoRouterState.of(context).uri.queryParameters['notice'] == 'forum-off';
    final updatedAt = feed.asData?.value.isNotEmpty == true
        ? feed.asData!.value
            .map((story) => story.publishedAt)
            .reduce((a, b) => a.isAfter(b) ? a : b)
        : null;

    return Scaffold(
      backgroundColor: MetricsPrimitives.gray50,
      body: Column(
        children: [
          MetricsPageHeader(
            title: title,
            actions: [
              MetricsSearchButton(
                onPressed: () => context.push('/news/search'),
              ),
              MetricsAvatarButton(
                onPressed: () => context.push('/profile'),
              ),
            ],
            bottom: Row(
              children: [
                MetricsSegmentedControl(
                  labels: const ['For you', 'Everyone'],
                  selectedIndex: personalized ? 0 : 1,
                  onSelected: (index) {
                    if (index == 0) {
                      if (!auth.isSignedIn) {
                        _requireSignIn(context, ref);
                        return;
                      }
                      ref
                          .read(personalizedFeedProvider.notifier)
                          .setPersonalized(true);
                    } else {
                      ref
                          .read(personalizedFeedProvider.notifier)
                          .setPersonalized(false);
                    }
                    ref.invalidate(top10Provider);
                  },
                ),
                const Spacer(),
                if (updatedAt != null)
                  MetricsText(
                    updatedFeedLabel(updatedAt),
                    tone: MetricsTextTone.tertiary,
                    color: MetricsPrimitives.gray500,
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(top10Provider);
                ref.invalidate(bannerProvider);
                await ref.read(top10Provider.future);
              },
              child: feed.when(
                loading: () => const MetricsLoadingState(label: 'Loading Top 10'),
                error: (error, _) => MetricsErrorState(
                  message: 'The Top 10 could not be loaded.',
                  onRetry: () => ref.invalidate(top10Provider),
                ),
                data: (stories) {
                  return ListView(
                    physics: physics,
                    padding: const EdgeInsets.fromLTRB(
                      MetricsSpacing.lg,
                      MetricsSpacing.lg,
                      MetricsSpacing.lg,
                      MetricsSpacing.giant,
                    ),
                    children: [
                      if (forumOff)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: MetricsSpacing.lg),
                          child: Material(
                            color: colors.bgSubtle,
                            borderRadius: MetricsRadius.lgAll,
                            child: const ListTile(
                              title: MetricsText(
                                'Forum is currently unavailable.',
                              ),
                              subtitle: MetricsText(
                                'You can keep reading News.',
                                tone: MetricsTextTone.secondary,
                              ),
                            ),
                          ),
                        ),
                      if (!dismissed)
                        banner.maybeWhen(
                          data: (value) {
                            if (value == null) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: MetricsSpacing.lg,
                              ),
                              child: MetricsBreakingBanner(
                                message: value.text,
                                onDismiss: () => ref
                                    .read(bannerDismissedProvider.notifier)
                                    .dismiss(),
                                onTap: () => context
                                    .push('/news/story/${value.storyId}'),
                              ),
                            );
                          },
                          orElse: () => const SizedBox.shrink(),
                        ),
                      for (final story in stories) ...[
                        StoryCard(
                          story: story,
                          saved: engagement.savedIds.contains(story.id),
                          liked: engagement.reactions[story.id] ==
                              StoryReaction.up,
                          onSave: () async {
                            final ok = await ref
                                .read(engagementProvider.notifier)
                                .toggleSave(story.id);
                            if (!ok && context.mounted) {
                              await _requireSignIn(context, ref);
                            }
                          },
                          onLike: () => ref
                              .read(engagementProvider.notifier)
                              .toggleLike(story.id),
                        ),
                        const SizedBox(height: MetricsSpacing.lg),
                      ],
                      TextButton(
                        onPressed: () => context.push('/news/all'),
                        child: const MetricsText(
                          'See all news',
                          variant: MetricsTextVariant.labelLarge,
                          tone: MetricsTextTone.link,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
