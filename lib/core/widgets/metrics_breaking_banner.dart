import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

/// Navy breaking card with an amber label, white message, and optional close.
class MetricsBreakingBanner extends StatelessWidget {
  const MetricsBreakingBanner({
    super.key,
    required this.message,
    this.onDismiss,
    this.onTap,
    this.label = 'BREAKING',
  });

  final String message;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.bgBrand,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      borderRadius: MetricsRadius.xlAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.xlAll,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            MetricsSpacing.lg,
            MetricsSpacing.md,
            MetricsSpacing.xs,
            MetricsSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgHighlight,
                        borderRadius: MetricsRadius.smAll,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.sm,
                          vertical: MetricsSpacing.xxs,
                        ),
                        child: MetricsText(
                          label,
                          variant: MetricsTextVariant.labelSmall,
                          tone: MetricsTextTone.onHighlight,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: MetricsSpacing.sm),
                    MetricsText(
                      message,
                      variant: MetricsTextVariant.titleMedium,
                      tone: MetricsTextTone.onBrand,
                    ),
                  ],
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  tooltip: 'Dismiss',
                  onPressed: onDismiss,
                  icon: Icon(Icons.close, color: colors.iconOnBrand),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
