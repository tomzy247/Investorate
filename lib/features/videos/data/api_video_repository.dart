import '../../../core/network/nairametrics_api_client.dart';
import '../domain/video.dart';
import 'mock_video_repository.dart';
import 'video_api_mapper.dart';
import 'video_repository.dart';

class ApiVideoRepository implements VideoRepository {
  ApiVideoRepository(
    this._client,
    this._fallback, {
    this.useMockFallback = true,
  });

  final NairametricsApiClient _client;
  final MockVideoRepository _fallback;
  final bool useMockFallback;

  @override
  Future<List<NmtvVideo>> fetchFeed() async {
    final json = await _client.getJson(
      '/api/v1/videos',
      query: {'limit': '30'},
    );
    final items = json['items'];
    if (items is! List || items.isEmpty) {
      return useMockFallback ? _fallback.fetchFeed() : const [];
    }
    return [
      for (final item in items)
        if (item is Map<String, dynamic>) mapVideoListItem(item),
    ];
  }

  @override
  Future<NmtvVideo> fetchById(String id) async {
    try {
      final json = await _client.getJson('/api/v1/videos/$id');
      final item = json['video'] as Map<String, dynamic>? ?? json;
      return mapVideoListItem(item);
    } catch (e) {
      if (!useMockFallback) rethrow;
      return _fallback.fetchById(id);
    }
  }
}