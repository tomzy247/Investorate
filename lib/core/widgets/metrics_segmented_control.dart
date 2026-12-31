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
    this.expanded = false,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (expanded && labels.length >= 2) {
      return _ExpandedSegmentedControl(
        labels: labels,
        selectedIndex: selectedIndex,
        onSelected: onSelected,
        colors: colors,
      );
    }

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
              colors: colors,
              onTap: () => onSelected(index),
            ),
        ],
      ),
    );
  }
}

class _ExpandedSegmentedControl extends StatelessWidget {
  const _ExpandedSegmentedControl({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    required this.colors,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final MetricsColors colors;

  @override
  Widget build(BuildContext context) {
    final clampedIndex = selectedIndex.clamp(0, labels.length - 1);

    return Container(
      width: double.infinity,
      height: 44,
      padding: const EdgeInsets.all(MetricsSpacing.xs),
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: MetricsRadius.fullAll,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / labels.length;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: segmentWidth * clampedIndex,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: MetricsRadius.fullAll,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < labels.length; index++)
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onSelected(index),
                          borderRadius: MetricsRadius.fullAll,
                          child: Center(
                            child: MetricsText(
                              labels[index],
                              variant: MetricsTextVariant.titleMedium,
                              tone: index == clampedIndex
                                  ? MetricsTextTone.primary
                                  : MetricsTextTone.secondary,
                              fontWeight: index == clampedIndex
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final MetricsColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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