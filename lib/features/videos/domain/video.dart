import '../../../core/models/category.dart';

class VideoStockChip {
  const VideoStockChip({
    required this.symbol,
    required this.changePercent,
  });

  final String symbol;
  final double changePercent;
}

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
    int commentCount = 0,
    List<String> hashtags = const [],
    List<VideoStockChip> stockChips = const [],
    String channelName = 'Nairametrics TV',
    this.relatedStoryId,
    this.mediaId,
  })  : _commentCount = commentCount,
        _hashtags = hashtags,
        _stockChips = stockChips,
        _channelName = channelName;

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
  final String? mediaId;

  final int? _commentCount;
  int get commentCount => _commentCount ?? 0;

  final List<String>? _hashtags;
  List<String> get hashtags => _hashtags ?? const [];

  final List<VideoStockChip>? _stockChips;
  List<VideoStockChip> get stockChips => _stockChips ?? const [];

  final String? _channelName;
  String get channelName => _channelName ?? 'Nairametrics TV';

  String captionAt(Duration position) {
    for (final caption in captions) {
      if (position >= caption.start && position < caption.end) {
        return caption.text;
      }
    }
    return '';
  }
}