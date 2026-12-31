import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../domain/story.dart';
import 'metrics_news_list_tile.dart';

class MetricsUpNextSection extends StatelessWidget {
  const MetricsUpNextSection({super.key, required this.stories});

  final List<Story> stories;

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MetricsText(
          'Up next',
          variant: MetricsTextVariant.headlineSmall,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: MetricsSpacing.lg),
        for (var index = 0; index < stories.length; index++) ...[
          if (index > 0) ...[
            const SizedBox(height: MetricsSpacing.lg),
            Divider(height: 1, thickness: 1, color: context.colors.borderDefault),
            const SizedBox(height: MetricsSpacing.lg),
          ],
          MetricsNewsListTile(story: stories[index]),
        ],
      ],
    );
  }
}