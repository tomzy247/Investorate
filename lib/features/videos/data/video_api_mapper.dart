import '../../../core/models/category.dart';
import '../domain/video.dart';
import '../../news/data/news_api_mapper.dart';

NmtvVideo mapVideoListItem(Map<String, dynamic> json) {
  final category = _videoCategory(json['category']);
  final thumbnail = json['thumbnail'] as Map<String, dynamic>? ?? const {};
  final media = json['media'] as Map<String, dynamic>? ?? const {};
  final mediaId = json['mediaId'] as String? ??
      media['id'] as String? ??
      media['mediaId'] as String?;

  final hls = json['hlsUrl'] as String? ??
      json['playbackUrl'] as String? ??
      media['hlsUrl'] as String? ??
      '';
  final mp4 = json['mp4Url'] as String? ?? media['mp4Url'] as String? ?? '';

  return NmtvVideo(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? json['headline'] as String? ?? '',
    description: _description(json),
    category: category,
    thumbnailUrl: thumbnail['url'] as String? ??
        json['thumbnailUrl'] as String? ??
        '',
    hlsUrl: hls,
    mp4Url: mp4,
    durationSeconds: (json['durationSec'] as num?)?.toInt() ??
        (json['durationSeconds'] as num?)?.toInt() ??
        0,
    likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    captions: const [],
    relatedStoryId: json['relatedArticleId'] as String? ??
        json['relatedStoryId'] as String?,
    mediaId: mediaId,
  );
}

String _description(Map<String, dynamic> json) {
  final direct = json['description'];
  if (direct is String && direct.isNotEmpty) return direct;
  final summary = json['summary'];
  if (summary is String) return summary;
  if (summary is List && summary.isNotEmpty) {
    return summary.map((e) => e.toString()).join('\n\n');
  }
  return '';
}

NewsCategory _videoCategory(dynamic category) {
  if (category is Map<String, dynamic>) {
    final name = category['name'] as String?;
    if (name != null) return NewsCategory.fromLabel(name);
    final slug = category['slug'] as String?;
    if (slug != null) return NewsCategory.fromLabel(categoryLabelFromSlug(slug));
  }
  return NewsCategory.markets;
}