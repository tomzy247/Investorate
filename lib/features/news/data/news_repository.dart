import '../../../core/models/category.dart';
import '../domain/story.dart';

abstract class NewsRepository {
  Future<List<Story>> fetchTop10({
    required bool personalized,
    required List<String> categories,
  });

  Future<List<Story>> fetchAll({NewsCategory? category});

  Future<Story> fetchById(String id);

  Future<BreakingBanner?> fetchBanner();
}
