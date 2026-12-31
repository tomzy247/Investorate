import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import 'metrics_video_ui_colors.dart';

Color metricsVideoSheetBackground(BuildContext context) {
  return context.colors.bgSurface;
}

Widget metricsVideoSheetHandle(BuildContext context) {
  final vui = context.videoUi;
  return Center(
    child: Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: vui.sheetHandle,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

Widget metricsVideoCollectionThumb(
  BuildContext context, {
  double size = 48,
}) {
  final colors = context.colors;
  return ClipRRect(
    borderRadius: BorderRadius.circular(MetricsRadius.md - 2),
    child: Image.network(
      'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=200',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(
        color: colors.bgSubtle,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(Icons.folder_outlined, color: colors.iconSecondary),
        ),
      ),
    ),
  );
}