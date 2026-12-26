import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_button.dart';
import 'metrics_text.dart';

class MetricsLoadingState extends StatelessWidget {
  const MetricsLoadingState({super.key, this.label = 'Loading'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: colors.bgAccent),
          const SizedBox(height: MetricsSpacing.lg),
          MetricsText(label),
        ],
      ),
    );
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
