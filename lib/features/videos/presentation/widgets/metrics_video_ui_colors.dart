import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';

/// Theme-aware colors for the videos feed (chrome, overlays, and sheets).
class MetricsVideoUiColors {
  const MetricsVideoUiColors({
    required this.pageBackground,
    required this.chromeBackground,
    required this.chromeIcon,
    required this.chromeTabSelected,
    required this.chromeTabMuted,
    required this.chromeTabUnderline,
    required this.marketStripBackground,
    required this.onVideoPrimary,
    required this.onVideoSecondary,
    required this.overlayPillBackground,
    required this.overlayPillForeground,
    required this.overlayCardBackground,
    required this.sideActionIcon,
    required this.transportScrim,
    required this.sliderActive,
    required this.sliderInactive,
    required this.sliderThumb,
    required this.followBorder,
    required this.errorButtonBackground,
    required this.errorButtonForeground,
    required this.sheetHandle,
    required this.sheetRowBackground,
    required this.sheetMutedText,
    required this.sheetInputFill,
    required this.topScrim,
    required this.bottomScrim,
  });

  factory MetricsVideoUiColors.of(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final colors = context.colors;

    if (isLight) {
      return MetricsVideoUiColors(
        pageBackground: colors.bgCanvas,
        chromeBackground: colors.bgSurface.withValues(alpha: 0.96),
        chromeIcon: colors.iconPrimary,
        chromeTabSelected: colors.textPrimary,
        chromeTabMuted: colors.textSecondary,
        chromeTabUnderline: colors.textPrimary,
        marketStripBackground: colors.bgAccentSubtle,
        onVideoPrimary: Colors.white,
        onVideoSecondary: Colors.white.withValues(alpha: 0.78),
        overlayPillBackground: Colors.white.withValues(alpha: 0.92),
        overlayPillForeground: colors.textPrimary,
        overlayCardBackground: Colors.black.withValues(alpha: 0.42),
        sideActionIcon: Colors.white,
        transportScrim: Colors.black.withValues(alpha: 0.28),
        sliderActive: colors.textLink,
        sliderInactive: Colors.white38,
        sliderThumb: Colors.white,
        followBorder: Colors.white70,
        errorButtonBackground: colors.bgSurface,
        errorButtonForeground: colors.textPrimary,
        sheetHandle: colors.borderStrong,
        sheetRowBackground: colors.bgSubtle,
        sheetMutedText: colors.textSecondary,
        sheetInputFill: colors.bgSubtle,
        topScrim: Colors.black.withValues(alpha: 0.35),
        bottomScrim: Colors.black.withValues(alpha: 0.78),
      );
    }

    return MetricsVideoUiColors(
      pageBackground: Colors.black,
      chromeBackground: Colors.transparent,
      chromeIcon: Colors.white.withValues(alpha: 0.92),
      chromeTabSelected: Colors.white,
      chromeTabMuted: Colors.white.withValues(alpha: 0.55),
      chromeTabUnderline: Colors.white,
      marketStripBackground: const Color(0xFFD9EEF3),
      onVideoPrimary: Colors.white,
      onVideoSecondary: Colors.white.withValues(alpha: 0.72),
      overlayPillBackground: Colors.black.withValues(alpha: 0.45),
      overlayPillForeground: Colors.white,
      overlayCardBackground: Colors.black.withValues(alpha: 0.55),
      sideActionIcon: Colors.white,
      transportScrim: Colors.black38,
      sliderActive: colors.textLink,
      sliderInactive: Colors.white24,
      sliderThumb: Colors.white,
      followBorder: Colors.white70,
      errorButtonBackground: Colors.white,
      errorButtonForeground: Colors.black,
      sheetHandle: Colors.white24,
      sheetRowBackground: Colors.white.withValues(alpha: 0.04),
      sheetMutedText: Colors.white60,
      sheetInputFill: Colors.white.withValues(alpha: 0.06),
      topScrim: Colors.black.withValues(alpha: 0.42),
      bottomScrim: Colors.black.withValues(alpha: 0.82),
    );
  }

  final Color pageBackground;
  final Color chromeBackground;
  final Color chromeIcon;
  final Color chromeTabSelected;
  final Color chromeTabMuted;
  final Color chromeTabUnderline;
  final Color marketStripBackground;
  final Color onVideoPrimary;
  final Color onVideoSecondary;
  final Color overlayPillBackground;
  final Color overlayPillForeground;
  final Color overlayCardBackground;
  final Color sideActionIcon;
  final Color transportScrim;
  final Color sliderActive;
  final Color sliderInactive;
  final Color sliderThumb;
  final Color followBorder;
  final Color errorButtonBackground;
  final Color errorButtonForeground;
  final Color sheetHandle;
  final Color sheetRowBackground;
  final Color sheetMutedText;
  final Color sheetInputFill;
  final Color topScrim;
  final Color bottomScrim;

  List<Color> get videoGradientColors => [
        topScrim,
        Colors.transparent,
        Colors.transparent,
        bottomScrim,
      ];

  List<double> get videoGradientStops => const [0, 0.2, 0.48, 1];
}

extension MetricsVideoUiContext on BuildContext {
  MetricsVideoUiColors get videoUi => MetricsVideoUiColors.of(this);
}