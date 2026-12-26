import '../../../core/models/category.dart';

class VideoCaption {
  const VideoCaption({
    required this.start,
    required this.end,
    required this.text,
  });

  final Duration start;
  final Duration end;
  final String text;
}

class NmtvVideo {
  const NmtvVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.thumbnailUrl,
    required this.hlsUrl,
    required this.mp4Url,
    required this.durationSeconds,
    required this.likeCount,
    required this.captions,
    this.relatedStoryId,
  });

  final String id;
  final String title;
  final String description;
  final NewsCategory category;
  final String thumbnailUrl;
  final String hlsUrl;
  final String mp4Url;
  final int durationSeconds;
  final int likeCount;
  final List<VideoCaption> captions;
  final String? relatedStoryId;

  String captionAt(Duration position) {
    for (final caption in captions) {
      if (position >= caption.start && position < caption.end) {
        return caption.text;
      }
    }
    return '';
  }
}
