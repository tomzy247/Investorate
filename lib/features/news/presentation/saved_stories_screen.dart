import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_news_data.dart';
import '../domain/story.dart';
import 'widgets/metrics_saved_story_tile.dart';

class _SavedStoryEntry {
  const _SavedStoryEntry({required this.story, required this.savedAt});

  final Story story;
  final DateTime savedAt;
}

class SavedStoriesScreen extends ConsumerWidget {
  const SavedStoriesScreen({super.key});

  List<_SavedStoryEntry> _entries(AppPrefs prefs, Set<String> savedIds) {
    final atMap = prefs.savedStorySavedAtEpochMs;
    final entries = <_SavedStoryEntry>[];
    for (final story in mockStories) {
      if (!savedIds.contains(story.id)) continue;
      final epoch = atMap[story.id];
      final savedAt = epoch != null
          ? DateTime.fromMillisecondsSinceEpoch(epoch)
          : DateTime.now();
      entries.add(_SavedStoryEntry(story: story, savedAt: savedAt));
    }
    entries.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return entries;
  }

  String _countSubtitle(int count) {
    final noun = count == 1 ? 'story' : 'stories';
    return '$count $noun · available offline';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final auth = ref.watch(authProvider);
    final savedIds = ref.watch(engagementProvider).savedIds;
    final prefs = ref.watch(prefsProvider);
    final entries = _entries(prefs, savedIds);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: MetricsSpacing.xs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                  ),
                  const MetricsText(
                    'Saved stories',
                    variant: MetricsTextVariant.headlineSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            if (auth.isSignedIn && entries.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MetricsSpacing.lg,
                  0,
                  MetricsSpacing.lg,
                  MetricsSpacing.sm,
                ),
                child: MetricsText(
                  _countSubtitle(entries.length),
                  variant: MetricsTextVariant.bodyMedium,
                  tone: MetricsTextTone.secondary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MetricsSpacing.lg,
                  0,
                  MetricsSpacing.lg,
                  MetricsSpacing.md,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.bgAccentSubtle,
                    borderRadius: MetricsRadius.lgAll,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MetricsSpacing.lg,
                      vertical: MetricsSpacing.md,
                    ),
                    child: MetricsText(
                      'Tip: swipe a story left to remove it',
                      variant: MetricsTextVariant.bodyMedium,
                      tone: MetricsTextTone.link,
                    ),
                  ),
                ),
              ),
            ],
            Expanded(
              child: !auth.isSignedIn
                  ? _SavedStoriesSignedOut(colors: colors)
                  : entries.isEmpty
                      ? _SavedStoriesEmpty(colors: colors)
                      : _SavedStoriesList(
                          entries: entries,
                          colors: colors,
                          onRemove: (storyId) {
                            unawaited(
                              ref
                                  .read(engagementProvider.notifier)
                                  .toggleSave(storyId),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedStoriesList extends StatelessWidget {
  const _SavedStoriesList({
    required this.entries,
    required this.colors,
    required this.onRemove,
  });

  final List<_SavedStoryEntry> entries;
  final MetricsColors colors;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.sm,
        MetricsSpacing.lg,
        MetricsSpacing.xxxl,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Column(
          children: [
            if (index > 0) ...[
              const SizedBox(height: MetricsSpacing.lg),
              Divider(
                height: 1,
                thickness: 1,
                color: colors.borderDefault,
              ),
              const SizedBox(height: MetricsSpacing.lg),
            ],
            Dismissible(
              key: ValueKey(entry.story.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => onRemove(entry.story.id),
              background: const _SwipeDeleteBackground(),
              child: Material(
                color: colors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: MetricsRadius.lgAll,
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  child: MetricsSavedStoryTile(
                    story: entry.story,
                    savedAt: entry.savedAt,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SwipeDeleteBackground extends StatelessWidget {
  const _SwipeDeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: MetricsSpacing.xxl),
      decoration: const BoxDecoration(
        color: MetricsPrimitives.red600,
        borderRadius: MetricsRadius.lgAll,
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delete_outline,
            color: MetricsPrimitives.gray0,
            size: 26,
          ),
          SizedBox(height: MetricsSpacing.xxs),
          MetricsText(
            'Delete',
            variant: MetricsTextVariant.labelSmall,
            color: MetricsPrimitives.gray0,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

class _SavedStoriesEmpty extends StatelessWidget {
  const _SavedStoriesEmpty({required this.colors});

  final MetricsColors colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.bgAccentSubtle,
              child: Icon(
                Icons.bookmark_outline,
                size: 32,
                color: colors.iconAccent,
              ),
            ),
            const SizedBox(height: MetricsSpacing.xxl),
            const MetricsText(
              'No saved stories yet',
              variant: MetricsTextVariant.headlineSmall,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.md),
            const MetricsText(
              'Tap the bookmark on any story to read it later, '
              'even offline.',
              variant: MetricsTextVariant.bodyLarge,
              tone: MetricsTextTone.secondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.xxxl),
            MetricsButton(
              label: 'Browse Top 10',
              variant: MetricsButtonVariant.secondary,
              onPressed: () => context.go('/news'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedStoriesSignedOut extends StatelessWidget {
  const _SavedStoriesSignedOut({required this.colors});

  final MetricsColors colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.bgAccentSubtle,
              child: Icon(
                Icons.bookmark_outline,
                size: 32,
                color: colors.iconAccent,
              ),
            ),
            const SizedBox(height: MetricsSpacing.xxl),
            const MetricsText(
              'Sign in to save stories',
              variant: MetricsTextVariant.headlineSmall,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.md),
            const MetricsText(
              'Your saved list syncs to your account.',
              variant: MetricsTextVariant.bodyLarge,
              tone: MetricsTextTone.secondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.xxxl),
            MetricsButton(
              label: 'Sign in',
              onPressed: () => context.push('/auth'),
            ),
          ],
        ),
      ),
    );
  }
}