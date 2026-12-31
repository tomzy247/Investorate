enum ForumReportReason {
  spam('Spam or misleading links'),
  scam('Scam or market manipulation'),
  harassment('Harassment or hate'),
  falseInfo('False information'),
  other('Something else');

  const ForumReportReason(this.label);
  final String label;
}

class ForumUser {
  const ForumUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.followerCount,
    this.followingCount = 0,
    this.postCount,
    this.joinedAt,
    this.disclosedHolds = const [],
    this.verified = false,
    this.role,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;
  final int followerCount;
  final int followingCount;
  final int? postCount;
  final DateTime? joinedAt;
  final List<String> disclosedHolds;
  final bool verified;
  final String? role;

  String get subtitle => role ?? bio;
}

class ForumPost {
  const ForumPost({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    required this.likeCount,
    required this.replyCount,
    required this.repostCount,
    this.quotedPostId,
    this.storyId,
    this.replyToId,
    this.pinned = false,
  });

  final String id;
  final String authorId;
  final String body;
  final DateTime createdAt;
  final int likeCount;
  final int replyCount;
  final int repostCount;
  final String? quotedPostId;
  final String? storyId;
  final String? replyToId;
  final bool pinned;

  bool get isReply => replyToId != null;

  ForumPost copyWith({
    int? likeCount,
    int? replyCount,
    int? repostCount,
  }) {
    return ForumPost(
      id: id,
      authorId: authorId,
      body: body,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      repostCount: repostCount ?? this.repostCount,
      quotedPostId: quotedPostId,
      storyId: storyId,
      replyToId: replyToId,
      pinned: pinned,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'likeCount': likeCount,
        'replyCount': replyCount,
        'repostCount': repostCount,
        'quotedPostId': quotedPostId,
        'storyId': storyId,
        'replyToId': replyToId,
        'pinned': pinned,
      };

  factory ForumPost.fromJson(Map<String, Object?> json) {
    return ForumPost(
      id: json['id']! as String,
      authorId: json['authorId']! as String,
      body: json['body']! as String,
      createdAt: DateTime.parse(json['createdAt']! as String),
      likeCount: json['likeCount']! as int,
      replyCount: json['replyCount']! as int,
      repostCount: json['repostCount']! as int,
      quotedPostId: json['quotedPostId'] as String?,
      storyId: json['storyId'] as String?,
      replyToId: json['replyToId'] as String?,
      pinned: json['pinned'] as bool? ?? false,
    );
  }
}

final tickerPattern = RegExp(r'\$[A-Z]{2,15}');

List<String> tickersIn(String body) {
  return tickerPattern
      .allMatches(body)
      .map((match) => match.group(0)!.substring(1))
      .toSet()
      .toList();
}
