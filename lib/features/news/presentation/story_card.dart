import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_story_actions.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../../core/widgets/metrics_ticker_chip.dart';
import '../domain/story.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.saved,
    required this.liked,
    required this.onSave,
    required this.onLike,
  });

  final Story story;
  final bool saved;
  final bool liked;
  final VoidCallback onSave;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final excerpt = story.summary.isEmpty ? null : story.summary.first;

    return Material(
      color: colors.bgSurface,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: MetricsRadius.xlAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/news/story/${story.id}'),
        borderRadius: MetricsRadius.xlAll,
        child: Padding(
          padding: const EdgeInsets.all(MetricsSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MetricsText(
                    '${story.rank}',
                    variant: MetricsTextVariant.headlineMedium,
                    tone: MetricsTextTone.link,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                  MetricsText(
                    story.category.label.toUpperCase(),
                    variant: MetricsTextVariant.labelMedium,
                    tone: MetricsTextTone.link,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                  MetricsText(
                    relativeTime(story.publishedAt),
                    variant: MetricsTextVariant.labelMedium,
                    tone: MetricsTextTone.tertiary,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.md),
              ClipRRect(
                borderRadius: MetricsRadius.lgAll,
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    story.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: colors.bgSubtle,
                      child: Icon(
                        Icons.image_outlined,
                        color: colors.iconSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsText(
                story.headline,
                variant: MetricsTextVariant.headlineSmall,
                fontWeight: FontWeight.w700,
              ),
              if (excerpt != null) ...[
                const SizedBox(height: MetricsSpacing.sm),
                MetricsText(
                  excerpt,
                  tone: MetricsTextTone.secondary,
                ),
              ],
              if (story.ticker != null && story.tickerChange != null) ...[
                const SizedBox(height: MetricsSpacing.md),
                MetricsTickerChip(
                  ticker: story.ticker!,
                  change: story.tickerChange!,
                ),
              ],
              const SizedBox(height: MetricsSpacing.md),
              Row(
                children: [
                  const MetricsText(
                    'Read more',
                    variant: MetricsTextVariant.labelLarge,
                    tone: MetricsTextTone.link,
                  ),
                  const Spacer(),
                  MetricsStoryActions(
                    liked: liked,
                    saved: saved,
                    onLike: onLike,
                    onSave: onSave,
                    onShare: () {
                      SharePlus.instance.share(
                        ShareParams(
                          text:
                              '${story.headline}\nhttps://nairametrics.com/story/${story.id}',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
