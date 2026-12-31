import 'package:flutter/material.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';

class MetricsFromVideoChip extends StatelessWidget {
  const MetricsFromVideoChip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: colors.bgAccentSubtle,
        borderRadius: MetricsRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MetricsSpacing.md,
              vertical: MetricsSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow_rounded, color: colors.textLink, size: 20),
                const SizedBox(width: MetricsSpacing.xs),
                MetricsText(
                  'From the video you were watching',
                  variant: MetricsTextVariant.labelMedium,
                  color: colors.textLink,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}