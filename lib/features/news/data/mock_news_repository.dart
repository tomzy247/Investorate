import '../../../core/models/category.dart';
import '../domain/story.dart';
import 'mock_news_data.dart';
import 'news_repository.dart';

class MockNewsRepository implements NewsRepository {
  @override
  Future<List<Story>> fetchTop10({
    required bool personalized,
    required List<String> categories,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final ranked = [...mockStories]..sort((a, b) => a.rank.compareTo(b.rank));
    if (!personalized || categories.isEmpty) {
      return ranked.take(10).toList();
    }

    final preferred = ranked
        .where((story) => categories.contains(story.category.label))
        .toList();
    final others = ranked
        .where((story) => !categories.contains(story.category.label))
        .toList();

    // Keep at least two slots for stories outside the reader's categories.
    final selected = <Story>[
      ...preferred.take(8),
      ...others.take(2),
    ];
    if (selected.length < 10) {
      selected.addAll(
        ranked.where((story) => !selected.contains(story)).take(10 - selected.length),
      );
    }
    return selected.take(10).toList();
  }

  @override
  Future<List<Story>> fetchAll({NewsCategory? category}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final stories = [...mockStories]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    if (category == null) return stories;
    return stories.where((story) => story.category == category).toList();
  }

  @override
  Future<Story> fetchById(String id) async {
    return mockStories.firstWhere((story) => story.id == id);
  }

  @override
  Future<BreakingBanner?> fetchBanner() async => mockBanner;
}
