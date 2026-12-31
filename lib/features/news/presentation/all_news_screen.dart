import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/category.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_chip.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/story.dart';
import 'widgets/metrics_news_list_tile.dart';

final allNewsProvider = FutureProvider<List<Story>>((ref) {
  final filter = ref.watch(allNewsCategoryProvider);
  return ref.watch(newsRepositoryProvider).fetchAll(category: filter.category);
});

class AllNewsScreen extends ConsumerWidget {
  const AllNewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final filter = ref.watch(allNewsCategoryProvider);
    final stories = ref.watch(allNewsProvider);

    return Scaffold(
      backgroundColor: colors.bgSurface,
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
                    'All news',
                    variant: MetricsTextVariant.headlineSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
                children: [
                  MetricsChip(
                    label: 'All',
                    selected: filter.category == null,
                    brandWhenSelected: true,
                    onTap: () {
                      ref
                          .read(allNewsCategoryProvider.notifier)
                          .setFilter(const NewsCategoryFilter.all());
                    },
                  ),
                  const SizedBox(width: MetricsSpacing.md),
                  for (final category in kAppCategories) ...[
                    MetricsChip(
                      label: category.label,
                      selected: filter.category == category,
                      brandWhenSelected: true,
                      onTap: () {
                        ref
                            .read(allNewsCategoryProvider.notifier)
                            .setFilter(NewsCategoryFilter.only(category));
                      },
                    ),
                    const SizedBox(width: MetricsSpacing.md),
                  ],
                ],
              ),
            ),
            const SizedBox(height: MetricsSpacing.sm),
            Expanded(
              child: stories.when(
                loading: () => const MetricsLoadingState(
                      skeleton: MetricsLoadingSkeleton.top10,
                    ),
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
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      MetricsSpacing.lg,
                      MetricsSpacing.md,
                      MetricsSpacing.lg,
                      MetricsSpacing.xxxl,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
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
                          MetricsNewsListTile(story: items[index]),
                        ],
                      );
                    },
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