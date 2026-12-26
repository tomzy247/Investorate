import '../domain/video.dart';
import 'mock_video_data.dart';
import 'video_repository.dart';

class MockVideoRepository implements VideoRepository {
  @override
  Future<List<NmtvVideo>> fetchFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return mockVideos;
  }

  @override
  Future<NmtvVideo> fetchById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    return mockVideos.firstWhere((video) => video.id == id);
  }
}
