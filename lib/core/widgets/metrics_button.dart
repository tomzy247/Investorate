import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

enum MetricsButtonVariant { primary, secondary, ghost, brand, destructive }

class MetricsButton extends StatelessWidget {
  const MetricsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MetricsButtonVariant.primary,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final MetricsButtonVariant variant;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;

    final (Color bg, Color fg, Color? border) = switch (variant) {
      MetricsButtonVariant.primary => (
          enabled ? colors.bgAccent : colors.bgDisabled,
          enabled ? colors.textOnAccent : colors.textDisabled,
          null,
        ),
      MetricsButtonVariant.brand => (
          enabled ? colors.bgBrand : colors.bgDisabled,
          enabled ? colors.textOnBrand : colors.textDisabled,
          null,
        ),
      MetricsButtonVariant.secondary => (
          colors.bgSurface,
          enabled ? colors.textPrimary : colors.textDisabled,
          colors.borderDefault,
        ),
      MetricsButtonVariant.ghost => (
          Colors.transparent,
          enabled ? colors.textLink : colors.textDisabled,
          null,
        ),
      MetricsButtonVariant.destructive => (
          enabled ? MetricsPrimitives.red600 : colors.bgDisabled,
          enabled ? MetricsPrimitives.gray0 : colors.textDisabled,
          null,
        ),
    };

    final child = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: MetricsSpacing.sm),
        ],
        MetricsText(
          label,
          variant: MetricsTextVariant.labelLarge,
          color: fg,
        ),
      ],
    );

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: 48,
      child: Material(
        color: bg,
        borderRadius: MetricsRadius.lgAll,
        child: InkWell(
          onTap: onPressed,
          borderRadius: MetricsRadius.lgAll,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: MetricsRadius.lgAll,
              border: border == null ? null : Border.all(color: border),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
