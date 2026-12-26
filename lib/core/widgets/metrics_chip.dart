import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

class MetricsChip extends StatelessWidget {
  const MetricsChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.bgAccentSubtle : colors.bgSubtle,
      borderRadius: MetricsRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.fullAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.md,
            vertical: MetricsSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: MetricsRadius.fullAll,
            border: Border.all(
              color: selected ? colors.bgAccent : colors.borderDefault,
            ),
          ),
          child: MetricsText(
            label,
            variant: MetricsTextVariant.labelMedium,
            tone: selected ? MetricsTextTone.link : MetricsTextTone.secondary,
          ),
        ),
      ),
    );
  }
}
