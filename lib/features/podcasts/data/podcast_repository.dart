import '../domain/podcast.dart';

abstract class PodcastRepository {
  Future<List<PodcastShow>> fetchShows();

  Future<PodcastShow> fetchShow(String id);

  Future<List<PodcastEpisode>> fetchEpisodes({String? showId});

  Future<PodcastEpisode> fetchEpisode(String id);
}
