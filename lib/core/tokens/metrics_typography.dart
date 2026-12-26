import 'package:flutter/material.dart';

import 'metrics_colors.dart';

/// Type roles from the METRICS Figma design system.
abstract final class MetricsTypography {
  static const sansFamily = 'Inter';
  static const serifFamily = 'SourceSerif4';

  static TextTheme textTheme(MetricsColors colors, {double scale = 1}) {
    TextStyle sans({
      required double fontSize,
      required double height,
      required FontWeight fontWeight,
      required Color color,
    }) {
      return TextStyle(
        fontFamily: sansFamily,
        fontSize: fontSize * scale,
        height: height,
        fontWeight: fontWeight,
        color: color,
      );
    }

    return TextTheme(
      displayLarge: sans(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      displayMedium: sans(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      headlineLarge: sans(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      headlineMedium: sans(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      headlineSmall: sans(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      titleLarge: sans(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      titleMedium: sans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      titleSmall: sans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: sans(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodyMedium: sans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodySmall: sans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
      labelLarge: sans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      labelMedium: sans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
      labelSmall: sans(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w500,
        color: colors.textTertiary,
      ),
    );
  }

  static TextStyle articleBody(MetricsColors colors, {double scale = 1}) {
    return TextStyle(
      fontFamily: serifFamily,
      fontSize: 18 * scale,
      height: 28 / 18,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );
  }

  static TextStyle numeric(MetricsColors colors, {double scale = 1}) {
    return TextStyle(
      fontFamily: sansFamily,
      fontSize: 20 * scale,
      height: 28 / 20,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: colors.textPrimary,
    );
  }

  static TextStyle pageTitle(MetricsColors colors, {double scale = 1}) {
    return TextStyle(
      fontFamily: sansFamily,
      fontSize: 34 * scale,
      height: 40 / 34,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: colors.textPrimary,
    );
  }
}

@immutable
class MetricsTypeStyles extends ThemeExtension<MetricsTypeStyles> {
  const MetricsTypeStyles({
    required this.pageTitle,
    required this.articleBody,
    required this.numeric,
  });

  final TextStyle pageTitle;
  final TextStyle articleBody;
  final TextStyle numeric;

  factory MetricsTypeStyles.from(MetricsColors colors, {double scale = 1}) {
    return MetricsTypeStyles(
      pageTitle: MetricsTypography.pageTitle(colors, scale: scale),
      articleBody: MetricsTypography.articleBody(colors, scale: scale),
      numeric: MetricsTypography.numeric(colors, scale: scale),
    );
  }

  @override
  MetricsTypeStyles copyWith({
    TextStyle? pageTitle,
    TextStyle? articleBody,
    TextStyle? numeric,
  }) {
    return MetricsTypeStyles(
      pageTitle: pageTitle ?? this.pageTitle,
      articleBody: articleBody ?? this.articleBody,
      numeric: numeric ?? this.numeric,
    );
  }

  @override
  MetricsTypeStyles lerp(ThemeExtension<MetricsTypeStyles>? other, double t) {
    if (other is! MetricsTypeStyles) return this;
    return MetricsTypeStyles(
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t)!,
      articleBody: TextStyle.lerp(articleBody, other.articleBody, t)!,
      numeric: TextStyle.lerp(numeric, other.numeric, t)!,
    );
  }
}

extension MetricsTypeStylesContext on BuildContext {
  MetricsTypeStyles get typeStyles =>
      Theme.of(this).extension<MetricsTypeStyles>()!;
}
