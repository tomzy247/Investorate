import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../domain/story.dart';

class MetricsNewsListTile extends StatelessWidget {
  const MetricsNewsListTile({super.key, required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final readMinutes = estimateReadMinutes(story.body);
    final meta = '${relativeTime(story.publishedAt)} · $readMinutes min read';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/news/story/${story.id}'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricsText(
                    story.category.label.toUpperCase(),
                    variant: MetricsTextVariant.labelMedium,
                    tone: MetricsTextTone.link,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                  const SizedBox(height: MetricsSpacing.sm),
                  MetricsText(
                    story.headline,
                    variant: MetricsTextVariant.titleLarge,
                    fontWeight: FontWeight.w700,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: MetricsSpacing.sm),
                  MetricsText(
                    meta,
                    variant: MetricsTextVariant.bodySmall,
                    tone: MetricsTextTone.secondary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: MetricsSpacing.lg),
            ClipRRect(
              borderRadius: MetricsRadius.mdAll,
              child: Image.network(
                story.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 80,
                  height: 80,
                  color: colors.bgSubtle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}