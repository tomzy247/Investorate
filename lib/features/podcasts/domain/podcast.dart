/// Category slug for home filter chips (not including [PodcastCategory.all]).
enum PodcastCategory {
  all,
  morningBrief,
  marketClose,
  interview;

  String get label => switch (this) {
        PodcastCategory.all => 'All',
        PodcastCategory.morningBrief => 'Morning Brief',
        PodcastCategory.marketClose => 'Market Close',
        PodcastCategory.interview => 'Interview',
      };
}

class PodcastShow {
  const PodcastShow({
    required this.id,
    required this.title,
    required this.host,
    required this.description,
    required this.artworkUrl,
    required this.featured,
    required this.scheduleLabel,
    required this.category,
    this.artworkVariant = 0,
    this.publisher = 'Nairametrics',
    this.episodeCount,
    this.scheduleHeadline,
  });

  final String id;
  final String title;
  final String host;
  final String description;
  final String artworkUrl;
  final bool featured;
  final String scheduleLabel;
  final PodcastCategory category;
  final int artworkVariant;
  final String publisher;
  final int? episodeCount;
  /// e.g. "Daily at 7am" on show detail.
  final String? scheduleHeadline;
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
    this.episodeNumber,
    this.mentionedTickers = const [],
    this.mediaId,
  });

  final String id;
  final String showId;
  final String title;
  final int? episodeNumber;
  final String description;
  final String audioUrl;
  final int durationSeconds;
  final DateTime publishedAt;
  final List<String> takeaways;
  final List<PodcastChapter> chapters;
  final String? relatedStoryId;
  final List<String> mentionedTickers;
  /// Play/progress API id (`/api/v1/media/{id}/play`).
  final String? mediaId;
}

int chapterDurationSeconds(List<PodcastChapter> chapters, int index) {
  if (index < 0 || index >= chapters.length) return 0;
  final start = chapters[index].startSeconds;
  final end = index + 1 < chapters.length
      ? chapters[index + 1].startSeconds
      : start + 600;
  return (end - start).clamp(1, 3600);
}

PodcastChapter? chapterAtPosition(List<PodcastChapter> chapters, int seconds) {
  PodcastChapter? active;
  for (final chapter in chapters) {
    if (chapter.startSeconds <= seconds) {
      active = chapter;
    } else {
      break;
    }
  }
  return active;
}

int chapterIndexAt(List<PodcastChapter> chapters, int seconds) {
  var index = 0;
  for (var i = 0; i < chapters.length; i++) {
    if (chapters[i].startSeconds <= seconds) index = i;
  }
  return index;
}
