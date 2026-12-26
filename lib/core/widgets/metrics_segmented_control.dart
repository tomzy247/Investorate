import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

class MetricsSegmentedControl extends StatelessWidget {
  const MetricsSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(MetricsSpacing.xs),
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: MetricsRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < labels.length; index++)
            _SegmentChip(
              label: labels[index],
              selected: index == selectedIndex,
              onTap: () => onSelected(index),
            ),
        ],
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.bgSurface : Colors.transparent,
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: MetricsRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.fullAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.sm,
          ),
          child: MetricsText(
            label,
            variant: MetricsTextVariant.titleMedium,
            tone: selected ? MetricsTextTone.primary : MetricsTextTone.secondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
