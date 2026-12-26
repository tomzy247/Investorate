import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/tokens/metrics_colors.dart';
import '../core/tokens/metrics_radius.dart';
import '../core/tokens/metrics_typography.dart';

ThemeData buildMetricsTheme({
  required Brightness brightness,
  double textScale = 1,
}) {
  final colors =
      brightness == Brightness.dark ? MetricsColors.dark : MetricsColors.light;
  final textTheme = MetricsTypography.textTheme(colors, scale: textScale);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: MetricsTypography.sansFamily,
    scaffoldBackgroundColor: colors.bgCanvas,
    canvasColor: colors.bgCanvas,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.bgAccent,
      onPrimary: colors.textOnAccent,
      secondary: colors.bgBrand,
      onSecondary: colors.textOnBrand,
      error: colors.textLoss,
      onError: colors.textOnAccent,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
    ),
    textTheme: textTheme,
    extensions: [
      colors,
      MetricsTypeStyles.from(colors, scale: textScale),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.bgSurface,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: textTheme.headlineSmall,
    ),
    dividerColor: colors.borderDefault,
    chipTheme: ChipThemeData(
      backgroundColor: colors.bgSubtle,
      selectedColor: colors.bgAccentSubtle,
      labelStyle: textTheme.labelMedium,
      side: BorderSide(color: colors.borderDefault),
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.bgSubtle,
      hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textTertiary),
      border: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderDefault),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderDefault),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: MetricsRadius.lgAll,
        borderSide: BorderSide(color: colors.borderFocus, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.bgBrand,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.textOnBrand),
    ),
  );
}
