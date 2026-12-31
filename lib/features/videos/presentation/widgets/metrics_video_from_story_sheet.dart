import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_button.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../../news/domain/story.dart';

Future<void> showVideoFromStorySheet({
  required BuildContext context,
  required WidgetRef ref,
  required String storyId,
  required Future<void> Function() onOpenArticle,
  required VoidCallback onKeepWatching,
}) async {
  final story = await ref.read(newsRepositoryProvider).fetchById(storyId);
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _FromStorySheet(
      story: story,
      onOpenArticle: () async {
        Navigator.of(context).pop();
        await onOpenArticle();
      },
      onKeepWatching: () {
        Navigator.of(context).pop();
        onKeepWatching();
      },
    ),
  );
}

class _FromStorySheet extends StatelessWidget {
  const _FromStorySheet({
    required this.story,
    required this.onOpenArticle,
    required this.onKeepWatching,
  });

  final Story story;
  final Future<void> Function() onOpenArticle;
  final VoidCallback onKeepWatching;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final readMinutes = estimateReadMinutes(story.body);

    return Container(
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(MetricsRadius.lg),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.sm,
        MetricsSpacing.lg,
        MediaQuery.paddingOf(context).bottom + MetricsSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.bgSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: MetricsSpacing.lg),
          MetricsText(
            'FROM THIS VIDEO',
            variant: MetricsTextVariant.labelSmall,
            tone: MetricsTextTone.tertiary,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: MetricsSpacing.md),
          Row(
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
                      variant: MetricsTextVariant.headlineSmall,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: MetricsSpacing.sm),
                    MetricsText(
                      '${relativeTime(story.publishedAt)} · $readMinutes min read',
                      variant: MetricsTextVariant.labelMedium,
                      tone: MetricsTextTone.tertiary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MetricsSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(MetricsRadius.md),
                child: Image.network(
                  story.imageUrl,
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: colors.bgSubtle,
                    child: SizedBox(
                      width: 88,
                      height: 88,
                      child: Icon(Icons.article_outlined, color: colors.iconSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: MetricsSpacing.xl),
          MetricsButton(
            label: 'Open article',
            onPressed: () => unawaited(onOpenArticle()),
          ),
          const SizedBox(height: MetricsSpacing.sm),
          TextButton(
            onPressed: onKeepWatching,
            child: MetricsText(
              'Keep watching',
              variant: MetricsTextVariant.labelLarge,
              color: colors.textLink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}