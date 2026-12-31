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
    this.brandWhenSelected = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool brandWhenSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final Color bg;
    final Color fg;
    final Color borderColor;
    final FontWeight weight;

    if (brandWhenSelected && selected) {
      bg = colors.bgBrand;
      fg = colors.textOnBrand;
      borderColor = colors.bgBrand;
      weight = FontWeight.w600;
    } else if (selected) {
      bg = colors.bgAccentSubtle;
      fg = colors.textLink;
      borderColor = colors.bgAccent;
      weight = FontWeight.w600;
    } else {
      bg = colors.bgSubtle;
      fg = colors.textPrimary;
      borderColor = colors.borderDefault;
      weight = FontWeight.w500;
    }

    return Material(
      color: bg,
      borderRadius: MetricsRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.fullAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: MetricsRadius.fullAll,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (brandWhenSelected && selected) ...[
                Icon(Icons.check, size: 18, color: fg),
                const SizedBox(width: MetricsSpacing.xs),
              ],
              MetricsText(
                label,
                variant: MetricsTextVariant.labelLarge,
                color: fg,
                fontWeight: weight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}