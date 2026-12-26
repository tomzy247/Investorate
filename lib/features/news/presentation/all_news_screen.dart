import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/category.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_chip.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/story.dart';

final allNewsProvider = FutureProvider<List<Story>>((ref) {
  final filter = ref.watch(allNewsCategoryProvider);
  return ref.watch(newsRepositoryProvider).fetchAll(category: filter.category);
});

class AllNewsScreen extends ConsumerWidget {
  const AllNewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(allNewsCategoryProvider);
    final stories = ref.watch(allNewsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'See all news',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
              children: [
                MetricsChip(
                  label: 'All',
                  selected: filter.category == null,
                  onTap: () {
                    ref
                        .read(allNewsCategoryProvider.notifier)
                        .setFilter(const NewsCategoryFilter.all());
                  },
                ),
                const SizedBox(width: MetricsSpacing.sm),
                for (final category in kAppCategories) ...[
                  MetricsChip(
                    label: category.label,
                    selected: filter.category == category,
                    onTap: () {
                      ref
                          .read(allNewsCategoryProvider.notifier)
                          .setFilter(NewsCategoryFilter.only(category));
                    },
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                ],
              ],
            ),
          ),
          Expanded(
            child: stories.when(
              loading: () => const MetricsLoadingState(),
              error: (_, _) => MetricsErrorState(
                message: 'Could not load recent stories.',
                onRetry: () => ref.invalidate(allNewsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const MetricsEmptyState(
                    title: 'No stories',
                    message: 'Nothing in this category yet.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(MetricsSpacing.lg),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final story = items[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: MetricsText(story.headline),
                      subtitle: MetricsText(
                        '${story.category.label} · ${relativeTime(story.publishedAt)}',
                        tone: MetricsTextTone.secondary,
                      ),
                      onTap: () => context.push('/news/story/${story.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
