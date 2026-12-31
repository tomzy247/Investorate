import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

class MetricsTickerChip extends StatelessWidget {
  const MetricsTickerChip({
    super.key,
    required this.ticker,
    required this.change,
  });

  final String ticker;
  final double change;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final positive = change >= 0;
    final changeLabel =
        '${positive ? '+' : ''}${change.toStringAsFixed(2)}%';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: BorderRadius.circular(MetricsRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MetricsSpacing.md,
          vertical: MetricsSpacing.xs + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MetricsText(
              ticker,
              variant: MetricsTextVariant.labelMedium,
              tone: MetricsTextTone.primary,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(width: MetricsSpacing.xs),
            MetricsText(
              '${positive ? '▲' : '▼'} $changeLabel',
              variant: MetricsTextVariant.labelMedium,
              tone: positive ? MetricsTextTone.gain : MetricsTextTone.loss,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
