import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

class MetricsPageHeader extends StatelessWidget {
  const MetricsPageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.bottom,
  });

  final String title;
  final List<Widget> actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            MetricsSpacing.xl,
            MetricsSpacing.sm,
            MetricsSpacing.lg,
            MetricsSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: MetricsText(
                      title,
                      variant: MetricsTextVariant.pageTitle,
                    ),
                  ),
                  ...actions,
                ],
              ),
              if (bottom != null) ...[
                const SizedBox(height: MetricsSpacing.lg),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
