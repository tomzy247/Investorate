import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../../news/domain/story.dart';

class MetricsForumStoryLinkCard extends StatelessWidget {
  const MetricsForumStoryLinkCard({
    super.key,
    required this.story,
    required this.onTap,
  });

  final Story story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.mdAll,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: MetricsRadius.mdAll,
            border: Border.all(color: colors.borderDefault),
          ),
          child: Padding(
            padding: const EdgeInsets.all(MetricsSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MetricsText(
                        story.category.label.toUpperCase(),
                        variant: MetricsTextVariant.labelSmall,
                        color: colors.textLink,
                        fontWeight: FontWeight.w700,
                      ),
                      const SizedBox(height: MetricsSpacing.xs),
                      MetricsText(
                        story.headline,
                        variant: MetricsTextVariant.titleSmall,
                        fontWeight: FontWeight.w700,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: MetricsSpacing.xs),
                      MetricsText(
                        'Nairametrics · ${relativeTime(story.publishedAt)}',
                        variant: MetricsTextVariant.labelSmall,
                        tone: MetricsTextTone.tertiary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: MetricsSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(MetricsRadius.sm),
                  child: Image.network(
                    story.imageUrl,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: colors.bgSubtle,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: Icon(
                          Icons.article_outlined,
                          color: colors.iconSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}