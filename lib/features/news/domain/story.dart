import '../../../core/models/category.dart';
import '../../../core/widgets/reaction_row.dart';

class KeyNumber {
  const KeyNumber({
    required this.label,
    required this.value,
    this.changePercent,
  });

  final String label;
  final String value;
  final double? changePercent;
}

class Story {
  const Story({
    required this.id,
    required this.rank,
    required this.category,
    required this.publishedAt,
    required this.headline,
    required this.summary,
    required this.body,
    required this.imageUrl,
    required this.upCount,
    required this.fireCount,
    required this.downCount,
    this.keyNumbers = const [],
    this.importance = 3,
    this.ticker,
    this.tickerChange,
  });

  final String id;
  final int rank;
  final NewsCategory category;
  final DateTime publishedAt;
  final String headline;
  final List<String> summary;
  final String body;
  final String imageUrl;
  final int upCount;
  final int fireCount;
  final int downCount;
  final List<KeyNumber> keyNumbers;
  final int importance;
  final String? ticker;
  final double? tickerChange;

  Story copyWith({
    int? upCount,
    int? fireCount,
    int? downCount,
  }) {
    return Story(
      id: id,
      rank: rank,
      category: category,
      publishedAt: publishedAt,
      headline: headline,
      summary: summary,
      body: body,
      imageUrl: imageUrl,
      upCount: upCount ?? this.upCount,
      fireCount: fireCount ?? this.fireCount,
      downCount: downCount ?? this.downCount,
      keyNumbers: keyNumbers,
      importance: importance,
      ticker: ticker,
      tickerChange: tickerChange,
    );
  }
}

class BreakingBanner {
  const BreakingBanner({
    required this.text,
    required this.storyId,
  });

  final String text;
  final String storyId;
}

class StoryEngagement {
  const StoryEngagement({
    this.savedIds = const {},
    this.reactions = const {},
  });

  final Set<String> savedIds;
  final Map<String, StoryReaction> reactions;

  StoryEngagement copyWith({
    Set<String>? savedIds,
    Map<String, StoryReaction>? reactions,
  }) {
    return StoryEngagement(
      savedIds: savedIds ?? this.savedIds,
      reactions: reactions ?? this.reactions,
    );
  }
}
