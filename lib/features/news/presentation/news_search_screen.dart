import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../domain/story.dart';

final newsSearchQueryProvider =
    NotifierProvider<NewsSearchQueryNotifier, String>(
  NewsSearchQueryNotifier.new,
);

class NewsSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final newsSearchResultsProvider = FutureProvider<List<Story>>((ref) async {
  final query = ref.watch(newsSearchQueryProvider).trim().toLowerCase();
  final stories = await ref.watch(newsRepositoryProvider).fetchAll();
  if (query.isEmpty) return stories;
  return stories.where((story) {
    final haystack = [
      story.headline,
      story.category.label,
      ...story.summary,
      story.body,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }).toList();
});

class NewsSearchScreen extends ConsumerStatefulWidget {
  const NewsSearchScreen({super.key});

  @override
  ConsumerState<NewsSearchScreen> createState() => _NewsSearchScreenState();
}

class _NewsSearchScreenState extends ConsumerState<NewsSearchScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(newsSearchQueryProvider.notifier).setQuery('');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(newsSearchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search stories',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          onChanged: (value) =>
              ref.read(newsSearchQueryProvider.notifier).setQuery(value),
        ),
      ),
      body: results.when(
        loading: () => const MetricsLoadingState(
              skeleton: MetricsLoadingSkeleton.top10,
            ),
        error: (_, _) => MetricsErrorState(
          message: 'Search could not be loaded.',
          onRetry: () => ref.invalidate(newsSearchResultsProvider),
        ),
        data: (stories) {
          if (stories.isEmpty) {
            return const MetricsEmptyState(
              title: 'No stories found',
              message: 'Try a company, ticker or topic.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            itemCount: stories.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final story = stories[index];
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
    );
  }
}
