import '../../../core/network/nairametrics_api_client.dart';
import '../domain/podcast.dart';
import 'mock_podcast_repository.dart';
import 'podcast_api_mapper.dart';
import 'podcast_repository.dart';

/// Live podcasts API with mock fallback when the API has no published shows yet.
class ApiPodcastRepository implements PodcastRepository {
  ApiPodcastRepository(
    this._client,
    this._fallback, {
    this.useMockFallback = true,
  });

  final NairametricsApiClient _client;
  final MockPodcastRepository _fallback;
  final bool useMockFallback;

  @override
  Future<List<PodcastShow>> fetchShows() async {
    final json = await _client.getJson('/api/v1/podcasts');
    final shows = <PodcastShow>[];
    var i = 0;
    final featured = json['featured'];
    if (featured is Map<String, dynamic>) {
      final showJson = featured['show'];
      if (showJson is Map<String, dynamic>) {
        shows.add(mapPodcastShow(showJson, variant: 0));
      } else if (featured['slug'] != null || featured['title'] != null) {
        shows.add(mapPodcastShow(featured, variant: 0));
      }
    }
    final rawShows = json['shows'];
    if (rawShows is List) {
      for (final item in rawShows) {
        if (item is Map<String, dynamic>) {
          shows.add(mapPodcastShow(item, variant: i % 3));
          i++;
        }
      }
    }
    if (shows.isEmpty) {
      return useMockFallback ? _fallback.fetchShows() : const [];
    }
    return shows;
  }

  @override
  Future<PodcastShow> fetchShow(String id) async {
    try {
      final json = await _client.getJson('/api/v1/podcasts/shows/$id');
      final showJson = json['show'] as Map<String, dynamic>? ?? json;
      return mapPodcastShow(showJson);
    } catch (e) {
      if (!useMockFallback) rethrow;
      return _fallback.fetchShow(id);
    }
  }

  @override
  Future<List<PodcastEpisode>> fetchEpisodes({String? showId}) async {
    if (showId != null) {
      try {
        final json =
            await _client.getJson('/api/v1/podcasts/shows/$showId', query: {
          'limit': '50',
        });
        final items = json['items'] ?? json['episodes'];
        if (items is List && items.isNotEmpty) {
          return [
            for (final item in items)
              if (item is Map<String, dynamic>)
                mapPodcastEpisode(item, showId: showId),
          ];
        }
      } catch (e) {
        if (!useMockFallback) rethrow;
      }
      if (useMockFallback) {
        return _fallback.fetchEpisodes(showId: showId);
      }
      return const [];
    }

    final shows = await fetchShows();
    final episodes = <PodcastEpisode>[];
    for (final show in shows) {
      episodes.addAll(await fetchEpisodes(showId: show.id));
    }
    if (episodes.isEmpty) {
      return useMockFallback ? _fallback.fetchEpisodes() : const [];
    }
    return episodes;
  }

  @override
  Future<PodcastEpisode> fetchEpisode(String id) async {
    try {
      final json = await _client.getJson('/api/v1/podcasts/episodes/$id');
      final showId = json['showSlug'] as String? ??
          json['showId'] as String? ??
          (json['show'] as Map<String, dynamic>?)?['slug'] as String? ??
          '';
      return mapPodcastEpisode(json, showId: showId);
    } catch (e) {
      if (!useMockFallback) rethrow;
      return _fallback.fetchEpisode(id);
    }
  }
}