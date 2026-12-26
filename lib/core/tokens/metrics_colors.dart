import 'package:flutter/material.dart';

/// Primitive palette from the METRICS Figma design system.
abstract final class MetricsPrimitives {
  static const gray0 = Color(0xFFFFFFFF);
  static const gray50 = Color(0xFFF7F8FA);
  static const gray100 = Color(0xFFF0F2F5);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray400 = Color(0xFF9CA3AF);
  static const gray500 = Color(0xFF6B7280);
  static const gray900 = Color(0xFF111827);

  static const navy500 = Color(0xFF546275);
  static const navy600 = Color(0xFF37475D);
  static const navy700 = Color(0xFF23354E);
  static const navy800 = Color(0xFF172A44);
  static const navy900 = Color(0xFF0B1F3A);
  static const navy950 = Color(0xFF071426);

  static const blue50 = Color(0xFFEEF3FF);
  static const blue300 = Color(0xFF96B5FF);
  static const blue400 = Color(0xFF6290FF);
  static const blue500 = Color(0xFF2E6BFF);
  static const blue600 = Color(0xFF275BD9);
  static const blue700 = Color(0xFF204BB2);
  static const blue900 = Color(0xFF122B66);

  static const amber50 = Color(0xFFFEF8ED);
  static const amber400 = Color(0xFFF7BC5A);
  static const amber500 = Color(0xFFF5A623);
  static const amber800 = Color(0xFF875B13);
  static const amber900 = Color(0xFF62420E);

  static const green50 = Color(0xFFECF8F1);
  static const green400 = Color(0xFF50BA77);
  static const green600 = Color(0xFF138B3F);
  static const green900 = Color(0xFF09411E);

  static const red50 = Color(0xFFFCEEEE);
  static const red400 = Color(0xFFE55C5C);
  static const red600 = Color(0xFFBB2020);
  static const red900 = Color(0xFF580F0F);
}

/// Semantic color roles for light and dark modes.
@immutable
class MetricsColors extends ThemeExtension<MetricsColors> {
  const MetricsColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSurfaceRaised,
    required this.bgSubtle,
    required this.bgBrand,
    required this.bgBrandPressed,
    required this.bgAccent,
    required this.bgAccentPressed,
    required this.bgAccentSubtle,
    required this.bgHighlight,
    required this.bgHighlightSubtle,
    required this.bgGainSubtle,
    required this.bgLossSubtle,
    required this.bgDisabled,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.textOnBrand,
    required this.textOnAccent,
    required this.textOnHighlight,
    required this.textLink,
    required this.textHighlight,
    required this.textGain,
    required this.textLoss,
    required this.textDisabled,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconAccent,
    required this.iconOnBrand,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.borderLoss,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceRaised;
  final Color bgSubtle;
  final Color bgBrand;
  final Color bgBrandPressed;
  final Color bgAccent;
  final Color bgAccentPressed;
  final Color bgAccentSubtle;
  final Color bgHighlight;
  final Color bgHighlightSubtle;
  final Color bgGainSubtle;
  final Color bgLossSubtle;
  final Color bgDisabled;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textInverse;
  final Color textOnBrand;
  final Color textOnAccent;
  final Color textOnHighlight;
  final Color textLink;
  final Color textHighlight;
  final Color textGain;
  final Color textLoss;
  final Color textDisabled;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconAccent;
  final Color iconOnBrand;
  final Color borderDefault;
  final Color borderStrong;
  final Color borderFocus;
  final Color borderLoss;

  static const light = MetricsColors(
    bgCanvas: MetricsPrimitives.gray50,
    bgSurface: MetricsPrimitives.gray0,
    bgSurfaceRaised: MetricsPrimitives.gray0,
    bgSubtle: MetricsPrimitives.gray100,
    bgBrand: MetricsPrimitives.navy900,
    bgBrandPressed: MetricsPrimitives.navy700,
    bgAccent: MetricsPrimitives.blue500,
    bgAccentPressed: MetricsPrimitives.blue600,
    bgAccentSubtle: MetricsPrimitives.blue50,
    bgHighlight: MetricsPrimitives.amber500,
    bgHighlightSubtle: MetricsPrimitives.amber50,
    bgGainSubtle: MetricsPrimitives.green50,
    bgLossSubtle: MetricsPrimitives.red50,
    bgDisabled: MetricsPrimitives.gray200,
    textPrimary: MetricsPrimitives.gray900,
    textSecondary: MetricsPrimitives.gray500,
    textTertiary: MetricsPrimitives.gray400,
    textInverse: MetricsPrimitives.gray0,
    textOnBrand: MetricsPrimitives.gray0,
    textOnAccent: MetricsPrimitives.gray0,
    textOnHighlight: MetricsPrimitives.gray900,
    textLink: MetricsPrimitives.blue500,
    textHighlight: MetricsPrimitives.amber800,
    textGain: MetricsPrimitives.green600,
    textLoss: MetricsPrimitives.red600,
    textDisabled: MetricsPrimitives.gray400,
    iconPrimary: MetricsPrimitives.gray900,
    iconSecondary: MetricsPrimitives.gray500,
    iconAccent: MetricsPrimitives.blue500,
    iconOnBrand: MetricsPrimitives.gray0,
    borderDefault: MetricsPrimitives.gray200,
    borderStrong: MetricsPrimitives.gray300,
    borderFocus: MetricsPrimitives.blue500,
    borderLoss: MetricsPrimitives.red600,
  );

  static const dark = MetricsColors(
    bgCanvas: MetricsPrimitives.navy950,
    bgSurface: MetricsPrimitives.navy900,
    bgSurfaceRaised: MetricsPrimitives.navy800,
    bgSubtle: MetricsPrimitives.navy800,
    bgBrand: MetricsPrimitives.blue600,
    bgBrandPressed: MetricsPrimitives.blue700,
    bgAccent: MetricsPrimitives.blue500,
    bgAccentPressed: MetricsPrimitives.blue600,
    bgAccentSubtle: MetricsPrimitives.blue900,
    bgHighlight: MetricsPrimitives.amber500,
    bgHighlightSubtle: MetricsPrimitives.amber900,
    bgGainSubtle: MetricsPrimitives.green900,
    bgLossSubtle: MetricsPrimitives.red900,
    bgDisabled: MetricsPrimitives.navy700,
    textPrimary: MetricsPrimitives.gray50,
    textSecondary: MetricsPrimitives.gray400,
    textTertiary: MetricsPrimitives.gray500,
    textInverse: MetricsPrimitives.gray900,
    textOnBrand: MetricsPrimitives.gray0,
    textOnAccent: MetricsPrimitives.gray0,
    textOnHighlight: MetricsPrimitives.gray900,
    textLink: MetricsPrimitives.blue300,
    textHighlight: MetricsPrimitives.amber400,
    textGain: MetricsPrimitives.green400,
    textLoss: MetricsPrimitives.red400,
    textDisabled: MetricsPrimitives.navy500,
    iconPrimary: MetricsPrimitives.gray50,
    iconSecondary: MetricsPrimitives.gray400,
    iconAccent: MetricsPrimitives.blue400,
    iconOnBrand: MetricsPrimitives.gray0,
    borderDefault: MetricsPrimitives.navy700,
    borderStrong: MetricsPrimitives.navy600,
    borderFocus: MetricsPrimitives.blue400,
    borderLoss: MetricsPrimitives.red400,
  );

  @override
  MetricsColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSurfaceRaised,
    Color? bgSubtle,
    Color? bgBrand,
    Color? bgBrandPressed,
    Color? bgAccent,
    Color? bgAccentPressed,
    Color? bgAccentSubtle,
    Color? bgHighlight,
    Color? bgHighlightSubtle,
    Color? bgGainSubtle,
    Color? bgLossSubtle,
    Color? bgDisabled,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textInverse,
    Color? textOnBrand,
    Color? textOnAccent,
    Color? textOnHighlight,
    Color? textLink,
    Color? textHighlight,
    Color? textGain,
    Color? textLoss,
    Color? textDisabled,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconAccent,
    Color? iconOnBrand,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderFocus,
    Color? borderLoss,
  }) {
    return MetricsColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceRaised: bgSurfaceRaised ?? this.bgSurfaceRaised,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      bgBrand: bgBrand ?? this.bgBrand,
      bgBrandPressed: bgBrandPressed ?? this.bgBrandPressed,
      bgAccent: bgAccent ?? this.bgAccent,
      bgAccentPressed: bgAccentPressed ?? this.bgAccentPressed,
      bgAccentSubtle: bgAccentSubtle ?? this.bgAccentSubtle,
      bgHighlight: bgHighlight ?? this.bgHighlight,
      bgHighlightSubtle: bgHighlightSubtle ?? this.bgHighlightSubtle,
      bgGainSubtle: bgGainSubtle ?? this.bgGainSubtle,
      bgLossSubtle: bgLossSubtle ?? this.bgLossSubtle,
      bgDisabled: bgDisabled ?? this.bgDisabled,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textInverse: textInverse ?? this.textInverse,
      textOnBrand: textOnBrand ?? this.textOnBrand,
      textOnAccent: textOnAccent ?? this.textOnAccent,
      textOnHighlight: textOnHighlight ?? this.textOnHighlight,
      textLink: textLink ?? this.textLink,
      textHighlight: textHighlight ?? this.textHighlight,
      textGain: textGain ?? this.textGain,
      textLoss: textLoss ?? this.textLoss,
      textDisabled: textDisabled ?? this.textDisabled,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconAccent: iconAccent ?? this.iconAccent,
      iconOnBrand: iconOnBrand ?? this.iconOnBrand,
      borderDefault: borderDefault ?? this.borderDefault,
      borderStrong: borderStrong ?? this.borderStrong,
      borderFocus: borderFocus ?? this.borderFocus,
      borderLoss: borderLoss ?? this.borderLoss,
    );
  }

  @override
  MetricsColors lerp(ThemeExtension<MetricsColors>? other, double t) {
    if (other is! MetricsColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return MetricsColors(
      bgCanvas: mix(bgCanvas, other.bgCanvas),
      bgSurface: mix(bgSurface, other.bgSurface),
      bgSurfaceRaised: mix(bgSurfaceRaised, other.bgSurfaceRaised),
      bgSubtle: mix(bgSubtle, other.bgSubtle),
      bgBrand: mix(bgBrand, other.bgBrand),
      bgBrandPressed: mix(bgBrandPressed, other.bgBrandPressed),
      bgAccent: mix(bgAccent, other.bgAccent),
      bgAccentPressed: mix(bgAccentPressed, other.bgAccentPressed),
      bgAccentSubtle: mix(bgAccentSubtle, other.bgAccentSubtle),
      bgHighlight: mix(bgHighlight, other.bgHighlight),
      bgHighlightSubtle: mix(bgHighlightSubtle, other.bgHighlightSubtle),
      bgGainSubtle: mix(bgGainSubtle, other.bgGainSubtle),
      bgLossSubtle: mix(bgLossSubtle, other.bgLossSubtle),
      bgDisabled: mix(bgDisabled, other.bgDisabled),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      textInverse: mix(textInverse, other.textInverse),
      textOnBrand: mix(textOnBrand, other.textOnBrand),
      textOnAccent: mix(textOnAccent, other.textOnAccent),
      textOnHighlight: mix(textOnHighlight, other.textOnHighlight),
      textLink: mix(textLink, other.textLink),
      textHighlight: mix(textHighlight, other.textHighlight),
      textGain: mix(textGain, other.textGain),
      textLoss: mix(textLoss, other.textLoss),
      textDisabled: mix(textDisabled, other.textDisabled),
      iconPrimary: mix(iconPrimary, other.iconPrimary),
      iconSecondary: mix(iconSecondary, other.iconSecondary),
      iconAccent: mix(iconAccent, other.iconAccent),
      iconOnBrand: mix(iconOnBrand, other.iconOnBrand),
      borderDefault: mix(borderDefault, other.borderDefault),
      borderStrong: mix(borderStrong, other.borderStrong),
      borderFocus: mix(borderFocus, other.borderFocus),
      borderLoss: mix(borderLoss, other.borderLoss),
    );
  }
}

extension MetricsColorsX on BuildContext {
  MetricsColors get colors =>
      Theme.of(this).extension<MetricsColors>() ?? MetricsColors.light;
}
