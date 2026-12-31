import 'package:flutter/material.dart';

import '../tokens/metrics_spacing.dart';
import 'metrics_button.dart';
import 'metrics_skeleton.dart';
import 'metrics_text.dart';

enum MetricsLoadingSkeleton {
  top10,
  article,
  videos,
  forum,
  podcasts,
  generic,
}

class MetricsLoadingState extends StatelessWidget {
  const MetricsLoadingState({
    super.key,
    this.skeleton = MetricsLoadingSkeleton.generic,
  });

  final MetricsLoadingSkeleton skeleton;

  @override
  Widget build(BuildContext context) {
    return switch (skeleton) {
      MetricsLoadingSkeleton.top10 => const MetricsTop10Skeleton(),
      MetricsLoadingSkeleton.article => const MetricsArticleSkeleton(),
      MetricsLoadingSkeleton.videos => const MetricsVideoFeedSkeleton(),
      MetricsLoadingSkeleton.forum => const MetricsForumFeedSkeleton(),
      MetricsLoadingSkeleton.podcasts => const MetricsPodcastsHomeSkeleton(),
      MetricsLoadingSkeleton.generic => const MetricsGenericSkeleton(),
    };
  }
}

class MetricsEmptyState extends StatelessWidget {
  const MetricsEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MetricsText(title, variant: MetricsTextVariant.headlineSmall),
            const SizedBox(height: MetricsSpacing.sm),
            MetricsText(
              message,
              textAlign: TextAlign.center,
              tone: MetricsTextTone.secondary,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: MetricsSpacing.lg),
              MetricsButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MetricsErrorState extends StatelessWidget {
  const MetricsErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return MetricsEmptyState(
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
    );
  }
}
