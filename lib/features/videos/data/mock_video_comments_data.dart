import '../domain/video_comment.dart';

const mockVideoComments = <String, List<VideoComment>>{
  'v2': [
    VideoComment(
      id: 'c1',
      authorName: 'Nairametrics TV',
      authorInitial: 'N',
      body:
          'Full story linked below — we’ll keep this thread updated as official FX sales continue.',
      minutesAgo: 120,
      likeCount: 312,
      isPinned: true,
      isVerified: true,
    ),
    VideoComment(
      id: 'c2',
      authorName: 'Tunde B.',
      authorInitial: 'TB',
      body:
          'Premium finally narrowing. \$GTCO had a strong session too.',
      minutesAgo: 48,
      likeCount: 128,
      likedByMe: true,
      stockSymbol: 'GTCO',
      stockChangePercent: 3.12,
      replyCount: 12,
    ),
    VideoComment(
      id: 'c3',
      authorName: 'Kemi E.',
      authorInitial: 'KE',
      body: 'Is this sustainable or just one-week noise?',
      minutesAgo: 48,
      likeCount: 74,
    ),
    VideoComment(
      id: 'c4',
      authorName: 'Ibrahim M.',
      authorInitial: 'IM',
      body: 'Importers on my desk say LC queues are easing slightly.',
      minutesAgo: 20,
      likeCount: 52,
    ),
  ],
};

List<VideoComment> commentsForVideo(String videoId) {
  return mockVideoComments[videoId] ?? mockVideoComments['v2']!;
}