import '../../../core/models/category.dart';
import '../../../core/network/html_text.dart';
import '../domain/story.dart';

class NewsTop10Payload {
  const NewsTop10Payload({required this.stories, this.banner});

  final List<Story> stories;
  final BreakingBanner? banner;
}

NewsTop10Payload mapNewsTop10(Map<String, dynamic> json) {
  final bannerJson = json['banner'];
  BreakingBanner? banner;
  if (bannerJson is Map<String, dynamic>) {
    final storyId = bannerJson['storyId'] as String? ??
        bannerJson['id'] as String? ??
        '';
    final text = bannerJson['headline'] as String? ??
        bannerJson['text'] as String? ??
        '';
    if (storyId.isNotEmpty && text.isNotEmpty) {
      banner = BreakingBanner(text: text, storyId: storyId);
    }
  }

  final items = json['items'];
  final stories = <Story>[];
  if (items is List) {
    for (final item in items) {
      if (item is Map<String, dynamic>) {
        stories.add(mapNewsListItem(item));
      }
    }
  }
  return NewsTop10Payload(stories: stories, banner: banner);
}

Story mapNewsListItem(Map<String, dynamic> json) {
  final rank = (json['rank'] as num?)?.toInt() ?? 0;
  final category = _mapCategory(json['category']);
  final summary = _summaryLines(json['summary']);
  final reactions = json['reactions'] as Map<String, dynamic>? ?? const {};
  final thumbnail = json['thumbnail'] as Map<String, dynamic>? ?? const {};
  final body = summary.isEmpty ? '' : summary.join('\n\n');

  return Story(
    id: json['id'] as String? ?? '',
    rank: rank,
    category: category,
    publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ??
        DateTime.now(),
    headline: json['headline'] as String? ?? '',
    summary: summary,
    body: body,
    imageUrl: thumbnail['url'] as String? ?? '',
    upCount: (reactions['thumbsUp'] as num?)?.toInt() ?? 0,
    fireCount: (reactions['fire'] as num?)?.toInt() ?? 0,
    downCount: (reactions['thumbsDown'] as num?)?.toInt() ?? 0,
  );
}

Story mapNewsDetail(Map<String, dynamic> json, {int rank = 0}) {
  final list = mapNewsListItem({...json, if (rank > 0) 'rank': rank});
  final html = json['contentHtml'] as String? ?? '';
  final body = html.isNotEmpty ? htmlToPlainText(html) : list.body;
  final keyNumbers = _mapKeyNumbers(json['keyNumbers']);

  return Story(
    id: list.id,
    rank: list.rank,
    category: list.category,
    publishedAt: list.publishedAt,
    headline: list.headline,
    summary: list.summary,
    body: body,
    imageUrl: list.imageUrl,
    upCount: list.upCount,
    fireCount: list.fireCount,
    downCount: list.downCount,
    keyNumbers: keyNumbers,
  );
}

List<String> _summaryLines(dynamic summary) {
  if (summary is List) {
    return summary.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
  }
  if (summary is String && summary.isNotEmpty) return [summary];
  return const [];
}

NewsCategory _mapCategory(dynamic category) {
  if (category is Map<String, dynamic>) {
    final name = category['name'] as String?;
    if (name != null) return NewsCategory.fromLabel(name);
    final slug = category['slug'] as String?;
    if (slug != null) {
      return NewsCategory.values.firstWhere(
        (c) => c.label.toLowerCase() == slug.toLowerCase(),
        orElse: () => NewsCategory.markets,
      );
    }
  }
  return NewsCategory.markets;
}

List<KeyNumber> _mapKeyNumbers(dynamic raw) {
  if (raw is! List) return const [];
  final out = <KeyNumber>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) continue;
    final label = item['label'] as String? ?? '';
    final value = item['value'] as String? ?? item['text'] as String? ?? '';
    if (label.isEmpty || value.isEmpty) continue;
    out.add(
      KeyNumber(
        label: label,
        value: value,
        changePercent: (item['changePercent'] as num?)?.toDouble(),
      ),
    );
  }
  return out;
}

String? categorySlug(NewsCategory category) =>
    category.label.toLowerCase();

String categoryLabelFromSlug(String slug) {
  return NewsCategory.values
      .firstWhere(
        (c) => c.label.toLowerCase() == slug.toLowerCase(),
        orElse: () => NewsCategory.markets,
      )
      .label;
}