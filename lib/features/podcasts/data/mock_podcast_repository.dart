import '../domain/podcast.dart';
import 'mock_podcast_data.dart';
import 'podcast_repository.dart';

class MockPodcastRepository implements PodcastRepository {
  @override
  Future<List<PodcastShow>> fetchShows() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return mockShows;
  }

  @override
  Future<PodcastShow> fetchShow(String id) async {
    return mockShows.firstWhere((show) => show.id == id);
  }

  @override
  Future<List<PodcastEpisode>> fetchEpisodes({String? showId}) async {
    if (showId == null) return mockEpisodes;
    return mockEpisodes.where((episode) => episode.showId == showId).toList();
  }

  @override
  Future<PodcastEpisode> fetchEpisode(String id) async {
    return mockEpisodes.firstWhere((episode) => episode.id == id);
  }
}
