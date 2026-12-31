import '../../../core/models/category.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/nairametrics_api_client.dart';
import '../domain/story.dart';
import 'news_api_mapper.dart';
import 'news_repository.dart';

class ApiNewsRepository implements NewsRepository {
  ApiNewsRepository(this._client);

  final NairametricsApiClient _client;
  NewsTop10Payload? _cachedTop10;
  String? _cachedTop10Key;

  Future<NewsTop10Payload> _loadTop10({
    required bool personalized,
    required List<String> categories,
  }) async {
    final cacheKey = '${personalized ? 'for_you' : 'all'}:${categories.join(',')}';
    if (_cachedTop10 != null && _cachedTop10Key == cacheKey) {
      return _cachedTop10!;
    }

    final query = <String, dynamic>{
      'mode': personalized ? 'for_you' : 'everyone',
    };
    if (personalized && categories.isNotEmpty) {
      query['categories'] =
          categories.map((label) => label.toLowerCase()).toList();
    }

    Map<String, dynamic> json;
    try {
      json = await _client.getJson('/api/v1/news/top10', query: query);
    } on ApiException {
      if (!personalized) rethrow;
      return _loadTop10(personalized: false, categories: const []);
    }
    final payload = mapNewsTop10(json);
    _cachedTop10 = payload;
    _cachedTop10Key = cacheKey;
    return payload;
  }

  @override
  Future<List<Story>> fetchTop10({
    required bool personalized,
    required List<String> categories,
  }) async {
    final payload = await _loadTop10(
      personalized: personalized,
      categories: categories,
    );
    return payload.stories;
  }

  @override
  Future<BreakingBanner?> fetchBanner() async {
    final payload = await _loadTop10(personalized: false, categories: const []);
    return payload.banner;
  }

  @override
  Future<List<Story>> fetchAll({NewsCategory? category}) async {
    final query = <String, dynamic>{'limit': '50'};
    if (category != null) {
      query['category'] = categorySlug(category)!;
    }
    final json = await _client.getJson('/api/v1/news', query: query);
    final items = json['items'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map<String, dynamic>) mapNewsListItem(item),
    ];
  }

  @override
  Future<Story> fetchById(String id) async {
    final json = await _client.getJson('/api/v1/news/$id');
    return mapNewsDetail(json);
  }
}