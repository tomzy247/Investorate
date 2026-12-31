import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../domain/story.dart';

class MetricsKeyNumbersCard extends StatelessWidget {
  const MetricsKeyNumbersCard({super.key, required this.items});

  final List<KeyNumber> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: MetricsRadius.lgAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MetricsText(
              'KEY NUMBERS',
              variant: MetricsTextVariant.labelSmall,
              color: MetricsPrimitives.navy500,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
            const SizedBox(height: MetricsSpacing.lg),
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(height: MetricsSpacing.md),
              _KeyNumberRow(item: items[index]),
            ],
          ],
        ),
      ),
    );
  }
}

class _KeyNumberRow extends StatelessWidget {
  const _KeyNumberRow({required this.item});

  final KeyNumber item;

  @override
  Widget build(BuildContext context) {
    final change = item.changePercent;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: MetricsText(
            item.label,
            variant: MetricsTextVariant.bodyMedium,
            tone: MetricsTextTone.secondary,
          ),
        ),
        if (change != null)
          _ChangeValue(value: item.value, changePercent: change)
        else
          MetricsText(
            item.value,
            variant: MetricsTextVariant.numeric,
            fontWeight: FontWeight.w700,
          ),
      ],
    );
  }
}

class _ChangeValue extends StatelessWidget {
  const _ChangeValue({
    required this.value,
    required this.changePercent,
  });

  final String value;
  final double changePercent;

  @override
  Widget build(BuildContext context) {
    final positive = changePercent >= 0;
    final changeLabel =
        '${positive ? '+' : ''}${changePercent.toStringAsFixed(2)}%';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MetricsText(
          value,
          variant: MetricsTextVariant.numeric,
          tone: positive ? MetricsTextTone.gain : MetricsTextTone.loss,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(width: MetricsSpacing.xxs),
        Icon(
          positive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          size: 22,
          color: positive ? context.colors.textGain : context.colors.textLoss,
        ),
        MetricsText(
          changeLabel,
          variant: MetricsTextVariant.labelMedium,
          tone: positive ? MetricsTextTone.gain : MetricsTextTone.loss,
          fontWeight: FontWeight.w700,
        ),
      ],
    );
  }
}