import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_typography.dart';

enum MetricsTextVariant {
  pageTitle,
  displayLarge,
  displayMedium,
  headlineLarge,
  headlineMedium,
  headlineSmall,
  titleLarge,
  titleMedium,
  titleSmall,
  bodyLarge,
  bodyMedium,
  bodySmall,
  labelLarge,
  labelMedium,
  labelSmall,
  article,
  numeric,
}

enum MetricsTextTone {
  primary,
  secondary,
  tertiary,
  inverse,
  link,
  accent,
  highlight,
  onHighlight,
  onBrand,
  onAccent,
  gain,
  loss,
}

class MetricsText extends StatelessWidget {
  const MetricsText(
    this.data, {
    super.key,
    this.variant = MetricsTextVariant.bodyMedium,
    this.tone,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.fontWeight,
    this.letterSpacing,
    this.fontSize,
  });

  final String data;
  final MetricsTextVariant variant;
  final MetricsTextTone? tone;
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final FontWeight? fontWeight;
  final double? letterSpacing;
  final double? fontSize;

  static TextStyle styleOf(
    BuildContext context, {
    MetricsTextVariant variant = MetricsTextVariant.bodyMedium,
    MetricsTextTone? tone,
    Color? color,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? fontSize,
  }) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final typeStyles = context.typeStyles;
    final base = switch (variant) {
      MetricsTextVariant.pageTitle => typeStyles.pageTitle,
      MetricsTextVariant.displayLarge => textTheme.displayLarge,
      MetricsTextVariant.displayMedium => textTheme.displayMedium,
      MetricsTextVariant.headlineLarge => textTheme.headlineLarge,
      MetricsTextVariant.headlineMedium => textTheme.headlineMedium,
      MetricsTextVariant.headlineSmall => textTheme.headlineSmall,
      MetricsTextVariant.titleLarge => textTheme.titleLarge,
      MetricsTextVariant.titleMedium => textTheme.titleMedium,
      MetricsTextVariant.titleSmall => textTheme.titleSmall,
      MetricsTextVariant.bodyLarge => textTheme.bodyLarge,
      MetricsTextVariant.bodyMedium => textTheme.bodyMedium,
      MetricsTextVariant.bodySmall => textTheme.bodySmall,
      MetricsTextVariant.labelLarge => textTheme.labelLarge,
      MetricsTextVariant.labelMedium => textTheme.labelMedium,
      MetricsTextVariant.labelSmall => textTheme.labelSmall,
      MetricsTextVariant.article => typeStyles.articleBody,
      MetricsTextVariant.numeric => typeStyles.numeric,
    };

    return (base ?? const TextStyle()).copyWith(
      color: color ?? _toneColor(colors, tone ?? _defaultTone(variant)),
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontSize: fontSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      data,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: styleOf(
        context,
        variant: variant,
        tone: tone,
        color: color,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        fontSize: fontSize,
      ),
    );
  }
}

MetricsTextTone _defaultTone(MetricsTextVariant variant) {
  return switch (variant) {
    MetricsTextVariant.bodySmall => MetricsTextTone.secondary,
    MetricsTextVariant.labelMedium => MetricsTextTone.secondary,
    MetricsTextVariant.labelSmall => MetricsTextTone.tertiary,
    _ => MetricsTextTone.primary,
  };
}

Color _toneColor(MetricsColors colors, MetricsTextTone tone) {
  return switch (tone) {
    MetricsTextTone.primary => colors.textPrimary,
    MetricsTextTone.secondary => colors.textSecondary,
    MetricsTextTone.tertiary => colors.textTertiary,
    MetricsTextTone.inverse => colors.textInverse,
    MetricsTextTone.link => colors.textLink,
    MetricsTextTone.accent => colors.textLink,
    MetricsTextTone.highlight => colors.textHighlight,
    MetricsTextTone.onHighlight => colors.textOnHighlight,
    MetricsTextTone.onBrand => colors.textOnBrand,
    MetricsTextTone.onAccent => colors.textOnAccent,
    MetricsTextTone.gain => colors.textGain,
    MetricsTextTone.loss => colors.textLoss,
  };
}
