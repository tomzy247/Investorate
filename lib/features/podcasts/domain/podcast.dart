class PodcastShow {
  const PodcastShow({
    required this.id,
    required this.title,
    required this.host,
    required this.description,
    required this.artworkUrl,
    required this.featured,
  });

  final String id;
  final String title;
  final String host;
  final String description;
  final String artworkUrl;
  final bool featured;
}

class PodcastChapter {
  const PodcastChapter({
    required this.title,
    required this.startSeconds,
  });

  final String title;
  final int startSeconds;
}

class PodcastEpisode {
  const PodcastEpisode({
    required this.id,
    required this.showId,
    required this.title,
    required this.description,
    required this.audioUrl,
    required this.durationSeconds,
    required this.publishedAt,
    required this.takeaways,
    required this.chapters,
    this.relatedStoryId,
  });

  final String id;
  final String showId;
  final String title;
  final String description;
  final String audioUrl;
  final int durationSeconds;
  final DateTime publishedAt;
  final List<String> takeaways;
  final List<PodcastChapter> chapters;
  final String? relatedStoryId;
}
