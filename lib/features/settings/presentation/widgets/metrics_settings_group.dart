import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';

class MetricsSettingsSectionHeader extends StatelessWidget {
  const MetricsSettingsSectionHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.sm,
        MetricsSpacing.lg,
        MetricsSpacing.sm,
      ),
      child: MetricsText(
        label,
        variant: MetricsTextVariant.labelSmall,
        tone: MetricsTextTone.tertiary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class MetricsSettingsSectionCard extends StatelessWidget {
  const MetricsSettingsSectionCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: MetricsRadius.lgAll,
          border: Border.all(color: colors.borderDefault),
        ),
        child: Column(children: children),
      ),
    );
  }
}

class MetricsSettingsDivider extends StatelessWidget {
  const MetricsSettingsDivider({super.key, this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Divider(
      height: 1,
      thickness: 1,
      color: colors.borderDefault,
      indent: indent,
    );
  }
}

class MetricsSettingsTile extends StatelessWidget {
  const MetricsSettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? trailingValue;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.lg,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetricsText(
                      title,
                      variant: MetricsTextVariant.bodyLarge,
                      fontWeight: FontWeight.w500,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: MetricsSpacing.xxs),
                      MetricsText(
                        subtitle!,
                        variant: MetricsTextVariant.bodySmall,
                        tone: MetricsTextTone.secondary,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else ...[
                if (trailingValue != null) ...[
                  MetricsText(
                    trailingValue!,
                    variant: MetricsTextVariant.bodyMedium,
                    tone: MetricsTextTone.secondary,
                  ),
                  const SizedBox(width: MetricsSpacing.xs),
                ],
                if (onTap != null)
                  Icon(Icons.chevron_right, color: colors.iconSecondary, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}