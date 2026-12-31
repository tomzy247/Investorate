class VideoComment {
  const VideoComment({
    required this.id,
    required this.authorName,
    required this.authorInitial,
    required this.body,
    required this.minutesAgo,
    required this.likeCount,
    this.isPinned = false,
    this.isVerified = false,
    this.likedByMe = false,
    this.stockSymbol,
    this.stockChangePercent,
    this.replyCount = 0,
  });

  final String id;
  final String authorName;
  final String authorInitial;
  final String body;
  final int minutesAgo;
  final int likeCount;
  final bool isPinned;
  final bool isVerified;
  final bool likedByMe;
  final String? stockSymbol;
  final double? stockChangePercent;
  final int replyCount;
}