import '../domain/video.dart';

abstract class VideoRepository {
  Future<List<NmtvVideo>> fetchFeed();
  Future<NmtvVideo> fetchById(String id);
}
