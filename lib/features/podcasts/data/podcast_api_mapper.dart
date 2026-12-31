import '../domain/podcast.dart';

PodcastShow mapPodcastShow(Map<String, dynamic> json, {int variant = 0}) {
  final slug = json['slug'] as String? ?? json['id'] as String? ?? '';
  final artwork = json['artworkUrl'] as String? ??
      json['artwork']?['url'] as String? ??
      '';
  return PodcastShow(
    id: slug,
    title: json['title'] as String? ?? '',
    host: json['host'] as String? ??
        json['hostName'] as String? ??
        'Nairametrics',
    description: json['description'] as String? ?? '',
    artworkUrl: artwork,
    featured: json['isFeatured'] as bool? ?? json['featured'] as bool? ?? false,
    scheduleLabel: json['scheduleLabel'] as String? ??
        json['schedule'] as String? ??
        '',
    scheduleHeadline: json['scheduleHeadline'] as String?,
    category: PodcastCategory.morningBrief,
    artworkVariant: variant,
    publisher: json['publisher'] as String? ?? 'Nairametrics',
    episodeCount: (json['episodeCount'] as num?)?.toInt(),
  );
}

PodcastEpisode mapPodcastEpisode(
  Map<String, dynamic> json, {
  required String showId,
}) {
  final chapters = <PodcastChapter>[];
  final rawChapters = json['chapters'];
  if (rawChapters is List) {
    for (final chapter in rawChapters) {
      if (chapter is! Map<String, dynamic>) continue;
      chapters.add(
        PodcastChapter(
          title: chapter['title'] as String? ?? '',
          startSeconds: (chapter['startSec'] as num?)?.toInt() ??
              (chapter['startSeconds'] as num?)?.toInt() ??
              0,
        ),
      );
    }
  }

  final takeaways = <String>[];
  final rawTakeaways = json['takeaways'];
  if (rawTakeaways is List) {
    takeaways.addAll(rawTakeaways.map((e) => e.toString()));
  }

  final media = json['media'];
  String? mediaId = json['mediaId'] as String? ??
      json['mediaAssetId'] as String?;
  if (media is Map<String, dynamic>) {
    mediaId ??= media['id'] as String? ?? media['mediaId'] as String?;
  }

  final audioUrl = json['audioUrl'] as String? ??
      json['playbackUrl'] as String? ??
      (media is Map<String, dynamic> ? media['url'] as String? : null) ??
      '';

  return PodcastEpisode(
    id: json['id'] as String? ?? '',
    showId: json['showId'] as String? ?? json['showSlug'] as String? ?? showId,
    title: json['title'] as String? ?? '',
    episodeNumber: (json['episodeNumber'] as num?)?.toInt(),
    description: json['description'] as String? ?? '',
    audioUrl: audioUrl,
    durationSeconds: (json['durationSec'] as num?)?.toInt() ??
        (json['durationSeconds'] as num?)?.toInt() ??
        0,
    publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ??
        DateTime.now(),
    takeaways: takeaways,
    chapters: chapters,
    relatedStoryId: json['relatedArticleId'] as String? ??
        json['relatedStoryId'] as String?,
    mentionedTickers: _tickers(json['mentionedTickers']),
    mediaId: mediaId,
  );
}

List<String> _tickers(dynamic raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e.toString()).toList();
}